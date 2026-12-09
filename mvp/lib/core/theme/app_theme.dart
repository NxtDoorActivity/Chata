import 'package:material_ui/material_ui.dart';

import 'mvp_colors.dart';
import 'mvp_tokens.dart';

/// Serif headings use the bundled Source Serif 4; the rest of the list covers
/// glyphs it lacks (e.g. CJK). Body text uses the platform sans (SF Pro /
/// Roboto) until a body font is chosen (DESIGN_SYSTEM.md).
const serifFamilyFallback = <String>[
  'Source Serif 4',
  'Georgia',
  'Noto Serif',
  'Times New Roman',
  'serif',
];

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light, MvpTokens.light);
  static ThemeData dark() => _build(Brightness.dark, MvpTokens.dark);

  static ThemeData _build(Brightness brightness, MvpTokens t) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: t.selection,
      onPrimary: t.onSelection,
      secondary: isDark ? MvpBrand.creamGold : MvpBrand.midnightNavy,
      onSecondary: isDark ? MvpBrand.navyDeep : MvpBrand.clinicalWhite,
      tertiary: MvpBrand.creamGold,
      onTertiary: MvpBrand.midnightNavy,
      error: t.error,
      onError: isDark ? MvpBrand.navyDeep : MvpBrand.clinicalWhite,
      surface: t.surface,
      onSurface: t.textPrimary,
      onSurfaceVariant: t.textSecondary,
      surfaceContainerHighest: t.surfaceElevated,
      surfaceContainerLowest: t.background,
      outline: t.border,
      outlineVariant: t.border,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: t.background,
    );

    final text = base.textTheme.apply(
      bodyColor: t.textPrimary,
      displayColor: t.textPrimary,
    );
    TextStyle? serif(TextStyle? s) => s?.copyWith(
      fontFamilyFallback: serifFamilyFallback,
      fontFamily: serifFamilyFallback.first,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.2,
    );

    return base.copyWith(
      extensions: [t],
      textTheme: text.copyWith(
        displaySmall: serif(text.displaySmall),
        headlineLarge: serif(text.headlineLarge),
        headlineMedium: serif(text.headlineMedium),
        headlineSmall: serif(text.headlineSmall),
        titleLarge: serif(text.titleLarge),
        bodyMedium: text.bodyMedium?.copyWith(color: t.textPrimary),
        bodySmall: text.bodySmall?.copyWith(color: t.textSecondary),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: t.background,
        foregroundColor: t.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: t.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: t.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: t.border, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          foregroundColor: t.textPrimary,
          side: BorderSide(color: t.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide(color: t.border),
        backgroundColor: t.surface,
        selectedColor: t.selection.withValues(alpha: 0.14),
        checkmarkColor: t.selection,
        labelStyle: TextStyle(color: t.textPrimary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: t.surface,
        indicatorColor: t.selection.withValues(alpha: 0.14),
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? t.selection
                : t.textSecondary,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: t.surface,
        indicatorColor: t.selection.withValues(alpha: 0.14),
        selectedIconTheme: IconThemeData(color: t.selection),
        unselectedIconTheme: IconThemeData(color: t.textSecondary),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: t.selection,
        linearTrackColor: t.border,
      ),
    );
  }

  /// Page changes without movement, for reduced motion (spec §32).
  static ThemeData withReducedMotion(ThemeData theme) => theme.copyWith(
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final p in TargetPlatform.values) p: const _NoTransition(),
      },
    ),
  );
}

class _NoTransition extends PageTransitionsBuilder {
  const _NoTransition();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
