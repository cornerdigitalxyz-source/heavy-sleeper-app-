import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/providers/providers.dart';
import '../../core/theme/app_theme.dart';
import 'alarm_format.dart';
import 'data/alarm_service.dart';
import 'data/alarm_spec_builder.dart';
import 'domain/challenges.dart';

class AlarmEditorScreen extends ConsumerStatefulWidget {
  const AlarmEditorScreen({super.key, this.alarmId});

  /// Null for a new alarm.
  final int? alarmId;

  @override
  ConsumerState<AlarmEditorScreen> createState() => _AlarmEditorScreenState();
}

class _AlarmEditorScreenState extends ConsumerState<AlarmEditorScreen> {
  TimeOfDay _time = const TimeOfDay(hour: 7, minute: 0);
  Set<int> _days = {1, 2, 3, 4, 5};
  final _label = TextEditingController();
  AlarmOptions _options = const AlarmOptions();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.alarmId;
    if (id != null) {
      final a = await ref.read(alarmServiceProvider).byId(id);
      if (a != null) {
        _time = TimeOfDay(hour: a.hour, minute: a.minute);
        _days = parseWeekdays(a.weekdays);
        _label.text = a.label;
        _options = AlarmOptions.fromJson(a.challenge);
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    // Android 13+: the ringing screen is launched from a notification, so ask
    // for notification permission when the first alarm is saved.
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        await Permission.notification.request();
      } catch (_) {
        // Reported on the reliability screen instead.
      }
    }
    final service = ref.read(alarmServiceProvider);
    var id = widget.alarmId;
    if (id == null) {
      id = await service.create(
        hour: _time.hour,
        minute: _time.minute,
        weekdays: _days,
        label: _label.text.trim(),
        options: _options,
      );
    } else {
      final existing = await service.byId(id);
      if (existing != null) {
        await service.update(
          existing.copyWith(
            hour: _time.hour,
            minute: _time.minute,
            weekdays: encodeWeekdays(_days),
            label: _label.text.trim(),
            challenge: _options.toJson(),
            enabled: true,
          ),
        );
      }
    }
    final result = await service.apply(id);
    if (!mounted) return;
    setState(() => _saving = false);
    final message = switch (result) {
      Scheduled(:final nextRing) =>
        'Alarm set. Rings ${describeCountdown(nextRing.difference(DateTime.now()))}.',
      NotScheduled(:final reason) => 'Saved, but not active: $reason',
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    context.pop();
  }

  Future<void> _delete() async {
    final id = widget.alarmId;
    if (id == null) return;
    await ref.read(alarmServiceProvider).delete(id);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isIos = defaultTargetPlatform == TargetPlatform.iOS;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.alarmId == null ? 'New alarm' : 'Edit alarm'),
        actions: [
          if (widget.alarmId != null)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(200, 96),
                    ),
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _time,
                      );
                      if (picked != null) setState(() => _time = picked);
                    },
                    child: Text(
                      hhmm(_time.hour, _time.minute),
                      style: theme.textTheme.displayLarge,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var d = 1; d <= 7; d++)
                      FilterChip(
                        label: Text(dayShort(d)),
                        selected: _days.contains(d),
                        onSelected: (on) =>
                            setState(() => on ? _days.add(d) : _days.remove(d)),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    describeDays(_days),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _label,
                  decoration: const InputDecoration(
                    labelText: 'Label (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Wake-up challenge', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<ChallengeType>(
                  segments: [
                    for (final t in ChallengeType.values)
                      ButtonSegment(value: t, label: Text(t.label)),
                  ],
                  selected: {_options.challenge},
                  onSelectionChanged: (s) => setState(
                    () => _options = _options.copyWith(challenge: s.first),
                  ),
                ),
                if (_options.challenge != ChallengeType.none) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Difficulty: ${['Easy', 'Medium', 'Hard'][_options.difficulty - 1]}',
                  ),
                  Slider(
                    value: _options.difficulty.toDouble(),
                    min: 1,
                    max: 3,
                    divisions: 2,
                    onChanged: (v) => setState(
                      () => _options = _options.copyWith(difficulty: v.round()),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text('Snooze', style: theme.textTheme.titleMedium),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Snoozes allowed'),
                  trailing: DropdownButton<int>(
                    value: _options.maxSnoozes,
                    items: [
                      for (final n in [0, 1, 2, 3])
                        DropdownMenuItem(
                          value: n,
                          child: Text(n == 0 ? 'None' : '$n'),
                        ),
                    ],
                    onChanged: (n) => setState(
                      () => _options = _options.copyWith(maxSnoozes: n),
                    ),
                  ),
                ),
                if (_options.maxSnoozes > 0)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Snooze length'),
                    trailing: DropdownButton<int>(
                      value: _options.snoozeMinutes,
                      items: [
                        for (final m in [5, 9, 10, 15])
                          DropdownMenuItem(value: m, child: Text('$m min')),
                      ],
                      onChanged: (m) => setState(
                        () => _options = _options.copyWith(snoozeMinutes: m),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      isIos
                          ? 'Escalation on iPhone: the system alarm sound rings, then up to '
                                '$backupCount backup alarms every $backupIntervalMinutes minutes until you '
                                'finish the challenge in this app. iPhone does not let apps raise '
                                'the volume, flash the torch or vibrate harder while an alarm rings.'
                          : 'Escalation: gentle chimes, then louder bells with vibration, then a '
                                'klaxon with screen flashes, then torch flashes and maximum vibration, '
                                'then a spoken message. Backup alarms follow every '
                                '$backupIntervalMinutes minutes until you finish the challenge.',
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(AppTheme.largeTarget),
                  ),
                  child: Text(_saving ? 'Saving...' : 'Save alarm'),
                ),
              ],
            ),
    );
  }
}
