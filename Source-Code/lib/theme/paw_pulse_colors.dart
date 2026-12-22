import 'package:material_ui/material_ui.dart';

/// Color tokens for the PawPulse pet-care visual identity.
///
/// Soft teal is the primary voice, paired with white and airy light surfaces
/// and a warm coral accent used sparingly for paws and care highlights.
abstract final class PawPulseColors {
  /// Primary soft teal.
  static const Color teal = Color(0xFF2BA79B);

  /// Deeper teal used for contrast, text and dark-mode highlights.
  static const Color tealDark = Color(0xFF14766E);
  static const Color tealDeep = Color(0xFF0B4F4B);

  /// Light teal tints for badges, containers and soft backgrounds.
  static const Color tealSoft = Color(0xFFE2F5F2);
  static const Color tealMist = Color(0xFFF3FAF9);
  static const Color mint = Color(0xFFBFECE5);

  /// Warm accent for paw beans, hearts and friendly highlights.
  static const Color coral = Color(0xFFFF9A76);
  static const Color coralSoft = Color(0xFFFFEDE5);

  /// White and light neutral surfaces.
  static const Color white = Colors.white;
  static const Color background = Color(0xFFF6FBFA);
  static const Color surface = Colors.white;
  static const Color ink = Color(0xFF163636);
  static const Color mutedInk = Color(0xFF5A7776);
  static const Color outline = Color(0xFFD5EBE8);

  /// Dark-mode surfaces.
  static const Color darkBackground = Color(0xFF0E1E1E);
  static const Color darkSurface = Color(0xFF162B2B);
  static const Color darkOutline = Color(0xFF294A47);
}
