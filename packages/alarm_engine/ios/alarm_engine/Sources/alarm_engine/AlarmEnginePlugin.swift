import AVFoundation
import CoreHaptics
import CoreMotion
import Flutter
import UIKit
import UserNotifications

#if canImport(AlarmKit)
  import AlarmKit
#endif

/// Native side of the alarm engine on iOS: capabilities, reliability checks,
/// and AlarmKit scheduling with a backup-alarm chain (see AlarmKitEngine).
public class AlarmEnginePlugin: NSObject, FlutterPlugin, AlarmEngineHostApi {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = AlarmEnginePlugin()
    AlarmEngineHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: instance)
  }

  // MARK: - Alarms

  private func unsupported() -> PigeonError {
    PigeonError(code: "unsupported", message: "Alarms need iOS 26 or later", details: nil)
  }

  func schedule(spec: AlarmSpec) async throws -> Int64 {
    #if canImport(AlarmKit)
      if #available(iOS 26.0, *) { return try await AlarmKitEngine.shared.schedule(spec) }
    #endif
    throw unsupported()
  }

  func cancel(alarmId: Int64) async throws {
    #if canImport(AlarmKit)
      if #available(iOS 26.0, *) {
        AlarmKitEngine.shared.cancel(alarmId)
        return
      }
    #endif
  }

  func scheduledAlarmIds() async throws -> [Int64] {
    #if canImport(AlarmKit)
      if #available(iOS 26.0, *) { return await AlarmKitEngine.shared.scheduledIds() }
    #endif
    return []
  }

  func getRingingAlarm() throws -> RingingAlarm? {
    #if canImport(AlarmKit)
      if #available(iOS 26.0, *) { return AlarmKitEngine.shared.awaitingChallenge() }
    #endif
    return nil
  }

  func dismiss(alarmId: Int64) async throws {
    #if canImport(AlarmKit)
      if #available(iOS 26.0, *) {
        try await AlarmKitEngine.shared.dismiss(alarmId)
        return
      }
    #endif
  }

  func snooze(alarmId: Int64) async throws -> Bool {
    #if canImport(AlarmKit)
      if #available(iOS 26.0, *) { return try await AlarmKitEngine.shared.snooze(alarmId) }
    #endif
    return false
  }

  func scheduleTest(spec: AlarmSpec, seconds: Int64) async throws {
    #if canImport(AlarmKit)
      if #available(iOS 26.0, *) {
        try await AlarmKitEngine.shared.scheduleTest(spec, seconds: seconds)
        return
      }
    #endif
    throw unsupported()
  }

  // MARK: - Capabilities

  func getCapabilities() throws -> DeviceCapabilities {
    let motion = CMMotionManager()
    return DeviceCapabilities(
      platform: "ios",
      osVersion: UIDevice.current.systemVersion,
      sdkInt: nil,
      manufacturer: "Apple",
      model: Self.hardwareModel(),
      hasFlash: AVCaptureDevice.default(for: .video)?.hasTorch ?? false,
      // Every iPhone vibrates; iPads do not. Core Haptics is the reliable proxy.
      hasVibrator: UIDevice.current.userInterfaceIdiom == .phone,
      hasAmplitudeControl: CHHapticEngine.capabilitiesForHardware().supportsHaptics,
      hasAccelerometer: motion.isAccelerometerAvailable,
      hasGyroscope: motion.isGyroAvailable,
      hasProximity: Self.hasProximitySensor(),
      hasLightSensor: false,
      hasStepCounter: CMPedometer.isStepCountingAvailable(),
      hasMicrophone: AVAudioSession.sharedInstance().isInputAvailable,
      alarmKitAvailable: Self.alarmKitAvailable
    )
  }

  private static var alarmKitAvailable: Bool {
    #if canImport(AlarmKit)
      if #available(iOS 26.0, *) { return true }
    #endif
    return false
  }

  private static func hardwareModel() -> String {
    var info = utsname()
    uname(&info)
    let mirror = Mirror(reflecting: info.machine)
    return mirror.children.reduce(into: "") { result, element in
      guard let value = element.value as? Int8, value != 0 else { return }
      result.append(Character(UnicodeScalar(UInt8(value))))
    }
  }

  /// iOS only reports proximity support by trying to enable monitoring.
  private static func hasProximitySensor() -> Bool {
    let device = UIDevice.current
    let wasEnabled = device.isProximityMonitoringEnabled
    device.isProximityMonitoringEnabled = true
    let supported = device.isProximityMonitoringEnabled
    device.isProximityMonitoringEnabled = wasEnabled
    return supported
  }

  // MARK: - Reliability

  func getReliabilityChecks() async throws -> [ReliabilityCheck] {
    var checks: [ReliabilityCheck] = [alarmKitCheck()]

    let settings = await UNUserNotificationCenter.current().notificationSettings()
    let notificationsState: CheckState
    switch settings.authorizationStatus {
    case .authorized, .provisional, .ephemeral: notificationsState = .ok
    // Notifications are only used for reminders; AlarmKit alarms do not need them.
    case .denied, .notDetermined: notificationsState = .warning
    @unknown default: notificationsState = .unknown
    }
    checks.append(
      ReliabilityCheck(id: "notifications", state: notificationsState, detail: nil, canOpenSettings: true))

    // iOS does not let apps detect these, so the screen explains them instead.
    checks.append(
      ReliabilityCheck(id: "app_not_hidden", state: .unknown, detail: nil, canOpenSettings: false))
    checks.append(
      ReliabilityCheck(id: "alarm_volume", state: .unknown, detail: nil, canOpenSettings: false))
    return checks
  }

  private func alarmKitCheck() -> ReliabilityCheck {
    #if canImport(AlarmKit)
      if #available(iOS 26.0, *) {
        let state: CheckState
        switch AlarmManager.shared.authorizationState {
        case .authorized: state = .ok
        case .denied: state = .blocked
        case .notDetermined: state = .warning
        @unknown default: state = .unknown
        }
        return ReliabilityCheck(
          id: "alarmkit_authorization", state: state, detail: nil, canOpenSettings: true)
      }
    #endif
    return ReliabilityCheck(
      id: "ios_version", state: .blocked, detail: UIDevice.current.systemVersion,
      canOpenSettings: false)
  }

  // MARK: - Settings

  func openSettingsFor(checkId: String) throws -> Bool {
    let urlString: String
    switch checkId {
    case "notifications":
      if #available(iOS 16.0, *) {
        urlString = UIApplication.openNotificationSettingsURLString
      } else {
        urlString = UIApplication.openSettingsURLString
      }
    case "alarmkit_authorization":
      urlString = UIApplication.openSettingsURLString
    default:
      return false
    }
    guard let url = URL(string: urlString) else { return false }
    DispatchQueue.main.async { UIApplication.shared.open(url) }
    return true
  }

  func requestAlarmAuthorization() async throws -> CheckState {
    #if canImport(AlarmKit)
      if #available(iOS 26.0, *) {
        do {
          switch try await AlarmManager.shared.requestAuthorization() {
          case .authorized: return .ok
          case .denied: return .blocked
          case .notDetermined: return .warning
          @unknown default: return .unknown
          }
        } catch {
          return .unknown
        }
      }
    #endif
    return .blocked
  }
}
