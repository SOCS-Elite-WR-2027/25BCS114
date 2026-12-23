import 'package:material_ui/material_ui.dart';

import '../theme/paw_pulse_colors.dart';
import '../theme/paw_pulse_styles.dart';

/// Draws PawPulse's paw-inspired mark from simple canvas shapes (no image assets).
class PawPulsePawPainter extends CustomPainter {
  const PawPulsePawPainter({required this.color, this.accentColor});

  final Color color;
  final Color? accentColor;

  static void _drawBean(
    Canvas canvas, {
    required double cx,
    required double cy,
    required double rx,
    required double ry,
    required double angle,
    required Paint paint,
    required double scale,
  }) {
    canvas.save();
    canvas.translate(cx * scale, cy * scale);
    canvas.rotate(angle);
    canvas.drawOval(
      Rect.fromLTWH(-rx * scale, -ry * scale, 2 * rx * scale, 2 * ry * scale),
      paint,
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Main paw pad: a soft, rounded heart-like bean.
    final pad = Path()
      ..moveTo(50 * scale, 44 * scale)
      ..cubicTo(
        72 * scale,
        44 * scale,
        84 * scale,
        57 * scale,
        82 * scale,
        72 * scale,
      )
      ..cubicTo(
        80 * scale,
        85 * scale,
        68 * scale,
        91 * scale,
        50 * scale,
        91 * scale,
      )
      ..cubicTo(
        32 * scale,
        91 * scale,
        20 * scale,
        85 * scale,
        18 * scale,
        72 * scale,
      )
      ..cubicTo(
        16 * scale,
        57 * scale,
        28 * scale,
        44 * scale,
        50 * scale,
        44 * scale,
      )
      ..close();
    canvas.drawPath(pad, paint);

    // Four toe beans arranged in a friendly arch.
    _drawBean(
      canvas,
      cx: 20,
      cy: 36,
      rx: 8.5,
      ry: 12,
      angle: -0.48,
      paint: paint,
      scale: scale,
    );
    _drawBean(
      canvas,
      cx: 39,
      cy: 24,
      rx: 9,
      ry: 13,
      angle: -0.18,
      paint: paint,
      scale: scale,
    );
    _drawBean(
      canvas,
      cx: 61,
      cy: 24,
      rx: 9,
      ry: 13,
      angle: 0.18,
      paint: paint,
      scale: scale,
    );
    _drawBean(
      canvas,
      cx: 80,
      cy: 36,
      rx: 8.5,
      ry: 12,
      angle: 0.48,
      paint: paint,
      scale: scale,
    );

    // Small warm accent dot gives the mark a playful pulse.
    if (accentColor != null) {
      canvas.drawCircle(
        Offset(50 * scale, 69 * scale),
        4.5 * scale,
        Paint()..color = accentColor!,
      );
    }
  }

  @override
  bool shouldRepaint(covariant PawPulsePawPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.accentColor != accentColor;
  }
}

/// Reusable PawPulse brand lockup: paw mark + wordmark (+ optional tagline).
///
/// Use [showWordmark: false] for compact app-bar or badge marks.
class PawPulseLogo extends StatelessWidget {
  const PawPulseLogo({
    super.key,
    this.size = 36,
    this.showWordmark = true,
    this.tagline,
    this.color,
    this.wordmarkColor,
    this.accentColor,
  });

  /// Side length of the paw mark in logical pixels.
  final double size;
  final bool showWordmark;
  final String? tagline;
  final Color? color;
  final Color? wordmarkColor;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final markColor = color ?? scheme.primary;
    final accent = accentColor ?? PawPulseColors.coral;
    final mark = ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: PawPulsePawPainter(color: markColor, accentColor: accent),
        ),
      ),
    );

    if (!showWordmark) {
      return Semantics(label: 'PawPulse', child: mark);
    }

    final titleColor = wordmarkColor ?? scheme.onSurface;
    return Semantics(
      label: 'PawPulse',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          SizedBox(width: size * 0.28),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Paw',
                    style: PawPulseTextStyles.brandTitle(
                      titleColor,
                      size * 0.62,
                    ),
                  ),
                  Text(
                    'Pulse',
                    style: PawPulseTextStyles.brandTitle(
                      markColor,
                      size * 0.62,
                    ),
                  ),
                ],
              ),
              if (tagline != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    tagline!,
                    style: PawPulseTextStyles.caption(scheme.onSurfaceVariant)
                        .copyWith(fontSize: size * 0.3),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
