import 'package:material_ui/material_ui.dart';

/// Wakara colours.
///
/// Night (dark theme) keeps the logo's look: deep navy, low blue light, soft
/// lavender. Day (light theme) uses the brand palette at roughly 70/20/10:
/// emerald dominant, warm cream secondary, antique gold accent.
abstract final class AppColors {
  // Night

  static const night = Color(0xFF0B1020);
  static const nightSurface = Color(0xFF141B2E);
  static const nightSurfaceHigh = Color(0xFF1D2640);
  static const lavender = Color(0xFFB9A7FF);
  static const moon = Color(0xFFE9E4FF);
  static const amber = Color(0xFFFFC46B);

  /// The warm end of the logo's crescent: the night theme's highlight.
  static const peach = Color(0xFFFFD3B6);
  static const danger = Color(0xFFFF7A7A);
  static const good = Color(0xFF7FDCB4);

  // Day
  static const emerald = Color(0xFF1B4332);
  static const emeraldLight = Color(0xFF2D6A4F);
  static const cream = Color(0xFFEFECE6);
  static const creamDeep = Color(0xFFE4DFD5);
  static const creamDeeper = Color(0xFFD9D3C7);
  static const gold = Color(0xFFC59B27);
  static const dayDanger = Color(0xFFB3261E);
}

abstract final class AppTheme {
  /// Minimum touch target on screens used while half asleep.
  static const largeTarget = 56.0;

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.lavender,
      onPrimary: AppColors.night,
      secondary: AppColors.peach,
      onSecondary: AppColors.night,
      tertiary: AppColors.amber,
      onTertiary: AppColors.night,
      surface: AppColors.night,
      onSurface: AppColors.moon,
      surfaceContainer: AppColors.nightSurface,
      surfaceContainerHigh: AppColors.nightSurfaceHigh,
      error: AppColors.danger,
    );
    return _base(scheme);
  }

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: AppColors.emerald,
      onPrimary: AppColors.cream,
      primaryContainer: AppColors.emeraldLight,
      onPrimaryContainer: AppColors.cream,
      // Gold is an accent only: it is too light on cream to carry text.
      secondary: AppColors.gold,
      onSecondary: AppColors.emerald,
      tertiary: AppColors.gold,
      onTertiary: AppColors.emerald,
      surface: AppColors.cream,
      onSurface: AppColors.emerald,
      onSurfaceVariant: AppColors.emeraldLight,
      surfaceContainer: AppColors.creamDeep,
      surfaceContainerHigh: AppColors.creamDeeper,
      outline: AppColors.emeraldLight,
      error: AppColors.dayDanger,
    );
    return _base(
      scheme,
      // The emerald bar keeps emerald the dominant colour in the day theme.
      navBar: AppColors.emerald,
      navIndicator: AppColors.gold.withValues(alpha: 0.35),
      navForeground: AppColors.cream,
    );
  }

  static ThemeData _base(
    ColorScheme scheme, {
    Color? navBar,
    Color? navIndicator,
    Color? navForeground,
  }) {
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
        backgroundColor: navBar ?? scheme.surfaceContainer,
        indicatorColor: navIndicator ?? scheme.primary.withValues(alpha: 0.18),
        height: 72,
        iconTheme: navForeground == null
            ? null
            : WidgetStatePropertyAll(IconThemeData(color: navForeground)),
        labelTextStyle: navForeground == null
            ? null
            : WidgetStatePropertyAll(TextStyle(color: navForeground)),
      ),
    );
  }
}
