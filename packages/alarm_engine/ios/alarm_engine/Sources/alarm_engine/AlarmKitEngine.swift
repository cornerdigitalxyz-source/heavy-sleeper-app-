import Foundation
import SwiftUI

#if canImport(AlarmKit)
  import AlarmKit

  /// AlarmKit needs a metadata type; this app keeps its data in UserDefaults.
  struct HeavySleeperAlarmMetadata: AlarmMetadata {}

  /// iOS alarm engine.
  ///
  /// AlarmKit always shows a system Stop button, so a wake-up challenge cannot
  /// block dismissal. Instead each occurrence is followed by backup alarms that
  /// are cancelled only when the challenge is completed in the app.
  ///
  /// Limits on iOS (documented in the Phase 1 plan): no app-controlled volume
  /// ramp, torch or haptics while ringing; the system alarm sound is used.
  @available(iOS 26.0, *)
  final class AlarmKitEngine {
    static let shared = AlarmKitEngine()

    private let manager = AlarmManager.shared
    private let defaults = UserDefaults.standard
    private let storeKey = "alarm_engine.alarms.v1"
    private let maxBackups = 5
    /// How long after the last backup the app still treats an occurrence as
    /// waiting for its challenge.
    private let awaitingGrace: TimeInterval = 60 * 60

    struct Stored: Codable {
      var alarmId: Int64
      var label: String
      var hour: Int
      var minute: Int
      var weekdays: [Int]
      var challengeType: String
      var challengeDifficulty: Int64
      var snoozeMinutes: Int64
      var maxSnoozes: Int64
      var backupIntervalMinutes: Int64
      var backupCount: Int64
      var mainId: UUID
      var backupIds: [UUID]
      /// When the current occurrence rings (or rang).
      var occurrence: Date
      var snoozesUsed: Int64
      var isTest: Bool
    }

    // MARK: - Store

    private func load() -> [Int64: Stored] {
      guard let data = defaults.data(forKey: storeKey),
        let list = try? JSONDecoder().decode([Stored].self, from: data)
      else { return [:] }
      return Dictionary(uniqueKeysWithValues: list.map { ($0.alarmId, $0) })
    }

    private func save(_ all: [Int64: Stored]) {
      if let data = try? JSONEncoder().encode(Array(all.values)) {
        defaults.set(data, forKey: storeKey)
      }
    }

    // MARK: - Authorization

    func ensureAuthorized() async throws {
      switch manager.authorizationState {
      case .authorized: return
      case .notDetermined:
        let state = try await manager.requestAuthorization()
        if state != .authorized { throw PigeonError(code: "alarm_denied", message: "Alarm permission denied", details: nil) }
      default:
        throw PigeonError(code: "alarm_denied", message: "Alarm permission denied", details: nil)
      }
    }

    // MARK: - Public API

    func schedule(_ spec: AlarmSpec) async throws -> Int64 {
      try await ensureAuthorized()
      var all = load()
      if let existing = all[spec.alarmId] { cancelOS(existing) }

      let weekdays = spec.weekdays.map { Int($0) }
      let occurrence = Self.nextOccurrence(hour: Int(spec.hour), minute: Int(spec.minute), weekdays: weekdays, after: Date())
      let mainId = UUID()
      let schedule: Alarm.Schedule
      if weekdays.isEmpty {
        schedule = .fixed(occurrence)
      } else {
        let days = weekdays.compactMap(Self.localeWeekday)
        schedule = .relative(
          Alarm.Schedule.Relative(
            time: Alarm.Schedule.Relative.Time(hour: Int(spec.hour), minute: Int(spec.minute)),
            repeats: .weekly(days)))
      }
      try await scheduleOS(id: mainId, schedule: schedule, title: spec.label.isEmpty ? "Wake up" : spec.label)

      var stored = Stored(
        alarmId: spec.alarmId, label: spec.label, hour: Int(spec.hour), minute: Int(spec.minute),
        weekdays: weekdays, challengeType: spec.challengeType,
        challengeDifficulty: spec.challengeDifficulty, snoozeMinutes: spec.snoozeMinutes,
        maxSnoozes: spec.maxSnoozes, backupIntervalMinutes: max(1, spec.backupIntervalMinutes),
        backupCount: min(spec.backupCount, Int64(maxBackups)), mainId: mainId, backupIds: [],
        occurrence: occurrence, snoozesUsed: 0, isTest: false)
      stored.backupIds = try await scheduleBackups(for: stored, after: occurrence)
      all[spec.alarmId] = stored
      save(all)
      return Int64(occurrence.timeIntervalSince1970 * 1000)
    }

    func scheduleTest(_ spec: AlarmSpec, seconds: Int64) async throws {
      try await ensureAuthorized()
      var all = load()
      if let existing = all[spec.alarmId] { cancelOS(existing) }
      let at = Date().addingTimeInterval(TimeInterval(seconds))
      let mainId = UUID()
      try await scheduleOS(id: mainId, schedule: .fixed(at), title: "Test alarm")
      var stored = Stored(
        alarmId: spec.alarmId, label: "Test alarm", hour: 0, minute: 0, weekdays: [],
        challengeType: spec.challengeType, challengeDifficulty: spec.challengeDifficulty,
        snoozeMinutes: spec.snoozeMinutes, maxSnoozes: 0, backupIntervalMinutes: 1,
        backupCount: min(spec.backupCount, 2), mainId: mainId, backupIds: [], occurrence: at,
        snoozesUsed: 0, isTest: true)
      stored.backupIds = try await scheduleBackups(for: stored, after: at)
      all[spec.alarmId] = stored
      save(all)
    }

    func cancel(_ alarmId: Int64) {
      var all = load()
      if let existing = all[alarmId] { cancelOS(existing) }
      all.removeValue(forKey: alarmId)
      save(all)
    }

    func scheduledIds() async -> [Int64] {
      await rollForwardExpired()
      return load().values.filter { !$0.isTest }.map { $0.alarmId }
    }

    /// The occurrence that has rung and is still waiting for its challenge.
    func awaitingChallenge(now: Date = Date()) -> RingingAlarm? {
      let candidates = load().values.filter { s in
        !s.backupIds.isEmpty && now >= s.occurrence && now < windowEnd(s)
      }
      guard let s = candidates.min(by: { $0.occurrence < $1.occurrence }) else { return nil }
      return RingingAlarm(
        alarmId: s.alarmId, label: s.label,
        ringAtEpochMs: Int64(s.occurrence.timeIntervalSince1970 * 1000),
        currentStage: 0, stageCount: 1, screenFlash: false,
        challengeType: s.challengeType, challengeDifficulty: s.challengeDifficulty,
        snoozesLeft: max(0, s.maxSnoozes - s.snoozesUsed), snoozeMinutes: s.snoozeMinutes)
    }

    /// Challenge passed: cancel this occurrence's backups and prepare the next.
    func dismiss(_ alarmId: Int64) async throws {
      var all = load()
      guard var s = all[alarmId] else { return }
      for id in s.backupIds { try? manager.cancel(id: id) }
      s.backupIds = []
      if s.weekdays.isEmpty || s.isTest {
        try? manager.cancel(id: s.mainId)
        all.removeValue(forKey: alarmId)
      } else {
        try? manager.stop(id: s.mainId)
        let next = Self.nextOccurrence(hour: s.hour, minute: s.minute, weekdays: s.weekdays, after: max(Date(), s.occurrence))
        s.occurrence = next
        s.snoozesUsed = 0
        s.backupIds = (try? await scheduleBackups(for: s, after: next)) ?? []
        all[alarmId] = s
      }
      save(all)
    }

    /// App-level snooze: one fixed alarm after the snooze time, plus backups.
    func snooze(_ alarmId: Int64) async throws -> Bool {
      var all = load()
      guard var s = all[alarmId], s.snoozesUsed < s.maxSnoozes else { return false }
      for id in s.backupIds { try? manager.cancel(id: id) }
      try? manager.stop(id: s.mainId)
      let at = Date().addingTimeInterval(TimeInterval(s.snoozeMinutes * 60))
      let snoozeId = UUID()
      try await scheduleOS(id: snoozeId, schedule: .fixed(at), title: "\(s.label.isEmpty ? "Alarm" : s.label) (snoozed)")
      s.occurrence = at
      s.snoozesUsed += 1
      s.backupIds = [snoozeId] + ((try? await scheduleBackups(for: s, after: at)) ?? [])
      all[alarmId] = s
      save(all)
      return true
    }

    // MARK: - Helpers

    private func windowEnd(_ s: Stored) -> Date {
      s.occurrence.addingTimeInterval(TimeInterval(s.backupIntervalMinutes * 60 * (s.backupCount + 1)) + awaitingGrace)
    }

    /// Repeating alarms whose waiting window ended without a dismissal get
    /// backups for their next occurrence. Runs whenever the app is active.
    private func rollForwardExpired() async {
      var all = load()
      var changed = false
      let now = Date()
      for (id, var s) in all where now >= windowEnd(s) {
        changed = true
        if s.weekdays.isEmpty || s.isTest {
          for b in s.backupIds { try? manager.cancel(id: b) }
          all.removeValue(forKey: id)
          continue
        }
        s.backupIds = []
        let next = Self.nextOccurrence(hour: s.hour, minute: s.minute, weekdays: s.weekdays, after: now)
        s.occurrence = next
        s.snoozesUsed = 0
        s.backupIds = (try? await scheduleBackups(for: s, after: next)) ?? []
        all[id] = s
      }
      if changed { save(all) }
    }

    private func scheduleBackups(for s: Stored, after date: Date) async throws -> [UUID] {
      var ids: [UUID] = []
      let interval = TimeInterval(s.backupIntervalMinutes * 60)
      for i in 0..<Int(s.backupCount) {
        let id = UUID()
        let at = date.addingTimeInterval(interval * Double(i + 1))
        try await scheduleOS(
          id: id, schedule: .fixed(at),
          title: "Backup alarm: open Heavy Sleeper and finish your wake-up challenge")
        ids.append(id)
      }
      return ids
    }

    private func scheduleOS(id: UUID, schedule: Alarm.Schedule, title: String) async throws {
      let alert = AlarmPresentation.Alert(
        title: LocalizedStringResource(stringLiteral: title),
        stopButton: AlarmButton(text: "Stop", textColor: .white, systemImageName: "stop.circle"),
        secondaryButton: nil,
        secondaryButtonBehavior: nil)
      let attributes = AlarmAttributes<HeavySleeperAlarmMetadata>(
        presentation: AlarmPresentation(alert: alert),
        metadata: HeavySleeperAlarmMetadata(),
        tintColor: Color(red: 0.73, green: 0.65, blue: 1.0))
      let configuration = AlarmManager.AlarmConfiguration<HeavySleeperAlarmMetadata>.alarm(
        schedule: schedule, attributes: attributes, stopIntent: nil, secondaryIntent: nil,
        sound: .default)
      _ = try await manager.schedule(id: id, configuration: configuration)
    }

    private func cancelOS(_ s: Stored) {
      try? manager.cancel(id: s.mainId)
      for id in s.backupIds { try? manager.cancel(id: id) }
    }

    /// ISO weekday (1 = Monday) to Locale.Weekday.
    static func localeWeekday(_ iso: Int) -> Locale.Weekday? {
      switch iso {
      case 1: return .monday
      case 2: return .tuesday
      case 3: return .wednesday
      case 4: return .thursday
      case 5: return .friday
      case 6: return .saturday
      case 7: return .sunday
      default: return nil
      }
    }

    /// Next time the wall-clock time occurs, in the device's current time zone.
    static func nextOccurrence(hour: Int, minute: Int, weekdays: [Int], after: Date) -> Date {
      let calendar = Calendar.current
      let days = weekdays.isEmpty ? [nil] : weekdays.map { Optional(($0 % 7) + 1) }  // ISO -> Calendar (1 = Sunday)
      let dates = days.compactMap { weekday -> Date? in
        var c = DateComponents()
        c.hour = hour
        c.minute = minute
        c.second = 0
        c.weekday = weekday
        return calendar.nextDate(
          after: after, matching: c, matchingPolicy: .nextTimePreservingSmallerComponents,
          repeatedTimePolicy: .first, direction: .forward)
      }
      return dates.min() ?? after.addingTimeInterval(86_400)
    }
  }
#endif
