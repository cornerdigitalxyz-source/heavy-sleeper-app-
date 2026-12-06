import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/providers/providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/alarm/ringing_gate.dart';

class HeavySleeperApp extends ConsumerStatefulWidget {
  const HeavySleeperApp({super.key});

  @override
  ConsumerState<HeavySleeperApp> createState() => _HeavySleeperAppState();
}

class _HeavySleeperAppState extends ConsumerState<HeavySleeperApp> {
  final GoRouter _router = buildRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = switch (ref.watch(themeModeSettingProvider).value) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
    return MaterialApp.router(
      title: 'Heavy Sleeper',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      routerConfig: _router,
      builder: (context, child) =>
          RingingGate(child: child ?? const SizedBox()),
    );
  }
}
