import 'package:material_ui/material_ui.dart';

/// Shared radii, spacing and elevation tokens used across PawPulse screens.
abstract final class PawPulseRadii {
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 24;
  static const double pill = 999;
}

abstract final class PawPulseSpacing {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class PawPulseShadows {
  /// Gentle teal-tinted shadow for elevated cards.
  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color(0x142BA79B),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];

  /// Subtle shadow for floating action buttons and chips.
  static const List<BoxShadow> button = [
    BoxShadow(
      color: Color(0x292BA79B),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];
}

/// Friendly typography helpers built on the Material 3 text scale.
abstract final class PawPulseTextStyles {
  static const String brandFontFamily = 'Roboto';

  static TextStyle brandTitle(Color color, [double fontSize = 22]) => TextStyle(
    fontFamily: brandFontFamily,
    fontSize: fontSize,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: color,
  );

  static TextStyle sectionTitle(Color color) => TextStyle(
    fontFamily: brandFontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: color,
  );

  static TextStyle caption(Color color) => TextStyle(
    fontFamily: brandFontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: color,
  );
}
