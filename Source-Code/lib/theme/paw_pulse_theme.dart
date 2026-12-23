import 'package:material_ui/material_ui.dart';

import 'paw_pulse_colors.dart';
import 'paw_pulse_styles.dart';

/// Material 3 light and dark themes for the PawPulse pet-care identity.
///
/// Built on the Common Template's Material design system (via `material_ui`),
/// with soft teal, white and airy light surfaces plus friendly rounded shapes.
abstract final class PawPulseTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final surface = isDark
        ? PawPulseColors.darkSurface
        : PawPulseColors.surface;
    final outline = isDark
        ? PawPulseColors.darkOutline
        : PawPulseColors.outline;
    final onSurface = isDark ? PawPulseColors.white : PawPulseColors.ink;
    final muted = isDark ? const Color(0xFFB7D4D1) : PawPulseColors.mutedInk;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: PawPulseColors.teal,
      brightness: brightness,
      primary: isDark ? PawPulseColors.mint : PawPulseColors.teal,
      onPrimary: isDark ? PawPulseColors.tealDeep : PawPulseColors.white,
      primaryContainer: isDark
          ? PawPulseColors.tealDark
          : PawPulseColors.tealSoft,
      onPrimaryContainer: isDark
          ? PawPulseColors.white
          : PawPulseColors.tealDeep,
      secondary: isDark ? PawPulseColors.coral : PawPulseColors.tealDark,
      onSecondary: isDark ? PawPulseColors.tealDeep : PawPulseColors.white,
      secondaryContainer: isDark
          ? const Color(0xFF3D3130)
          : PawPulseColors.coralSoft,
      onSecondaryContainer: isDark
          ? PawPulseColors.coralSoft
          : const Color(0xFF7A3A24),
      tertiary: isDark ? PawPulseColors.mint : PawPulseColors.coral,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: muted,
      outline: outline,
      outlineVariant: outline,
      surfaceTint: PawPulseColors.teal,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: colorScheme);

    return base.copyWith(
      scaffoldBackgroundColor: isDark
          ? PawPulseColors.darkBackground
          : PawPulseColors.background,
      iconTheme: IconThemeData(color: colorScheme.primary),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 68,
        titleTextStyle: PawPulseTextStyles.brandTitle(onSurface, 21),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: colorScheme.primary.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PawPulseRadii.lg),
          side: BorderSide(color: outline, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: PawPulseSpacing.lg,
            vertical: 14,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(PawPulseRadii.pill)),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.5)),
          padding: const EdgeInsets.symmetric(
            horizontal: PawPulseSpacing.lg,
            vertical: 14,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(PawPulseRadii.pill)),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        focusElevation: 4,
        hoverElevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: colorScheme.primary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: colorScheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colorScheme.onPrimaryContainer
                : muted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? colorScheme.onPrimaryContainer
                : muted,
          );
        }),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: colorScheme.primaryContainer,
        labelStyle: TextStyle(
          color: colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide.none,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(PawPulseRadii.pill)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? PawPulseColors.darkSurface
            : PawPulseColors.tealMist,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: PawPulseSpacing.md,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PawPulseRadii.md),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PawPulseRadii.md),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PawPulseRadii.md),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
      ),
      dividerTheme: DividerThemeData(color: outline, space: 1, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.primary,
        contentTextStyle: TextStyle(color: colorScheme.onPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PawPulseRadii.md),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      textTheme: base.textTheme.copyWith(
        displaySmall: base.textTheme.displaySmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
          color: onSurface,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
          color: onSurface,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: onSurface,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(color: onSurface),
        bodySmall: base.textTheme.bodySmall?.copyWith(color: muted),
      ),
    );
  }
}
