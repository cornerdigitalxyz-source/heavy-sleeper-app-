import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/alarm/alarm_editor_screen.dart';
import '../../features/alarm/alarm_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/insights/insights_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/reliability/reliability_screen.dart';
import '../../features/sleep/breathing/breathing_screen.dart';
import '../../features/sleep/guided/guided_screen.dart';
import '../../features/sleep/sleep_screen.dart';

GoRouter buildRouter() => GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _Shell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/sleep', builder: (_, _) => const SleepScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/alarm', builder: (_, _) => const AlarmScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/insights',
              builder: (_, _) => const InsightsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
          ],
        ),
      ],
    ),
    GoRoute(path: '/reliability', builder: (_, _) => const ReliabilityScreen()),
    GoRoute(
      path: '/sleep/breathing',
      builder: (_, _) => const BreathingScreen(),
    ),
    GoRoute(path: '/sleep/guided', builder: (_, _) => const GuidedScreen()),
    GoRoute(path: '/alarm/new', builder: (_, _) => const AlarmEditorScreen()),
    GoRoute(
      path: '/alarm/:id',
      builder: (_, state) => AlarmEditorScreen(
        alarmId: int.tryParse(state.pathParameters['id'] ?? ''),
      ),
    ),
  ],
);

class _Shell extends StatelessWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: shell.currentIndex,
      onDestinationSelected: (i) =>
          shell.goBranch(i, initialLocation: i == shell.currentIndex),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.bedtime_outlined),
          selectedIcon: Icon(Icons.bedtime),
          label: 'Sleep',
        ),
        NavigationDestination(
          icon: Icon(Icons.alarm_outlined),
          selectedIcon: Icon(Icons.alarm),
          label: 'Alarm',
        ),
        NavigationDestination(
          icon: Icon(Icons.insights_outlined),
          selectedIcon: Icon(Icons.insights),
          label: 'Insights',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    ),
  );
}
