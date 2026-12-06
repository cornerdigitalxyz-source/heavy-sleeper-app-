import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    final themeMode = ref.watch(themeModeSettingProvider).value ?? 'dark';
    final analytics = ref.watch(analyticsOptInProvider).value ?? false;
    final caps = ref.watch(capabilitiesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const _Header('Appearance'),
          RadioGroup<String>(
            groupValue: themeMode,
            onChanged: (v) => db.setSetting(SettingKeys.themeMode, v ?? 'dark'),
            child: const Column(
              children: [
                RadioListTile(value: 'dark', title: Text('Night (dark)')),
                RadioListTile(value: 'light', title: Text('Day (light)')),
                RadioListTile(value: 'system', title: Text('Follow system')),
              ],
            ),
          ),
          const _Header('Privacy'),
          SwitchListTile(
            value: analytics,
            onChanged: (v) => db.setSetting(SettingKeys.analyticsOptIn, '$v'),
            title: const Text('Share anonymous usage statistics'),
            subtitle: const Text(
              'Off by default. Never includes sleep, health or audio data.',
            ),
          ),
          const _Header('Alarm'),
          ListTile(
            leading: const Icon(Icons.verified_outlined),
            title: const Text('Alarm reliability'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/reliability'),
          ),
          const _Header('This device'),
          caps.when(
            loading: () =>
                const ListTile(title: Text('Reading device features...')),
            error: (e, _) =>
                ListTile(title: Text('Could not read device features: $e')),
            data: (c) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(label: Text('${c.manufacturer} ${c.model}')),
                  Chip(label: Text('${c.platform} ${c.osVersion}')),
                  for (final (name, has) in [
                    ('Torch', c.hasFlash),
                    ('Vibration', c.hasVibrator),
                    ('Motion', c.hasAccelerometer),
                    ('Step counter', c.hasStepCounter),
                    ('Microphone', c.hasMicrophone),
                    ('Proximity', c.hasProximity),
                    ('Light sensor', c.hasLightSensor),
                    if (c.platform == 'ios') ('AlarmKit', c.alarmKitAvailable),
                  ])
                    Chip(
                      avatar: Icon(has ? Icons.check : Icons.close, size: 16),
                      label: Text(name),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.labelLarge),
  );
}
