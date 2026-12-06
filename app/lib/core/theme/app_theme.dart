import 'package:material_ui/material_ui.dart';

/// Night-first palette: deep navy, low blue light, soft lavender accent.
abstract final class AppColors {
  static const night = Color(0xFF0B1020);
  static const nightSurface = Color(0xFF141B2E);
  static const nightSurfaceHigh = Color(0xFF1D2640);
  static const lavender = Color(0xFFB9A7FF);
  static const moon = Color(0xFFE9E4FF);
  static const amber = Color(0xFFFFC46B);
  static const danger = Color(0xFFFF7A7A);
  static const good = Color(0xFF7FDCB4);
}

abstract final class AppTheme {
  /// Minimum touch target on screens used while half asleep.
  static const largeTarget = 56.0;

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.lavender,
      onPrimary: AppColors.night,
      secondary: AppColors.amber,
      onSecondary: AppColors.night,
      surface: AppColors.night,
      onSurface: AppColors.moon,
      surfaceContainer: AppColors.nightSurface,
      surfaceContainerHigh: AppColors.nightSurfaceHigh,
      error: AppColors.danger,
    );
    return _base(scheme);
  }

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF5B4BC4),
      brightness: Brightness.light,
    );
    return _base(scheme);
  }

  static ThemeData _base(ColorScheme scheme) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(largeTarget, largeTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primary.withValues(alpha: 0.18),
        height: 72,
      ),
    );
  }
}
