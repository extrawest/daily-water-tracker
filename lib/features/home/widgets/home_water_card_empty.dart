import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/common/assets.dart';

class HomeWaterCardEmpty extends StatelessWidget {
  const HomeWaterCardEmpty({
    super.key,
    required this.title,
  });

  final String title;

  // Slightly paler / “washed” blue like in the reference.
  static const Color _mutedBlueText = Color(0xFFB3C2D4);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final h = c.maxHeight;

        // Tune these ratios against the reference screenshot.
        final glassW = (h * 0.50).clamp(185.0, 235.0);
        // Push the content slightly down to match the reference spacing.
        final glassTop = (h * 0.26).clamp(60.0, 100.0);
        final textTop = (h * 0.735).clamp(270.0, h - 84.0);

        return Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: glassTop,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: glassW,
                    child: Stack(
                      clipBehavior: Clip.none, // allow glow to spread sideways
                      alignment: Alignment.center,
                      children: [
                        // Soft glow behind the glass.
                        //
                        // Requirements from the reference:
                        // - hard stop at the image bottom edge (no glow below)
                        // - no side clipping (glow spreads left/right)
                        Positioned(
                          left: -glassW * 0.28,
                          right: -glassW * 0.28,
                          top: 0,
                          bottom: 0,
                          child: const ClipRect(
                            // Clip only by the image bounds (prevents blur bleeding below bottom).
                            child: IgnorePointer(
                              child: CustomPaint(
                                painter: _GlassGlowPainter(),
                              ),
                            ),
                          ),
                        ),
                        Image.asset(
                          glassOfWater,
                          filterQuality: FilterQuality.high,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: textTop,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize:
                      (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) +
                      2,
                  color: _mutedBlueText,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GlassGlowPainter extends CustomPainter {
  const _GlassGlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // The reference glow looks like a “sun”:
    // strongest near the bottom edge of the image, then fading up and out.
    final r = Rect.fromLTWH(0, 0, size.width, size.height);

    final bottom = r.bottom;
    final sunCenter = Offset(r.left + r.width * 0.5, bottom);
    final sunRadius = r.width * 0.78;

    final sunPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30)
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFBFD1E6).withValues(alpha: 0.50),
          const Color(0xFFBFD1E6).withValues(alpha: 0.24),
          const Color(0xFFBFD1E6).withValues(alpha: 0.06),
          const Color(0xFFBFD1E6).withValues(alpha: 0.00),
        ],
        // Fade out a bit sooner to match the reference edges.
        stops: const [0.0, 0.30, 0.52, 1.0],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: sunRadius));

    // Draw an oval so the glow spreads more horizontally (like in the screenshot).
    final ovalRect = Rect.fromCenter(
      center: Offset(sunCenter.dx, bottom - r.height * 0.06),
      width: r.width * 0.92,
      height: r.height * 0.95,
    );
    canvas.drawOval(ovalRect, sunPaint);

    // Bright “hotspot” right at the glass bottom edge.
    final hotspotPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFFBFD1E6).withValues(alpha: 0.62),
              const Color(0xFFBFD1E6).withValues(alpha: 0.22),
              const Color(0xFFBFD1E6).withValues(alpha: 0.00),
            ],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(
            Rect.fromCircle(
              center: Offset(r.left + r.width * 0.5, bottom - r.height * 0.02),
              radius: r.width * 0.24,
            ),
          );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(r.left + r.width * 0.5, bottom - r.height * 0.02),
        width: r.width * 0.46,
        height: r.height * 0.20,
      ),
      hotspotPaint,
    );

    // Subtle base line right at the bottom edge (clipped by parent).
    final lineRect = Rect.fromCenter(
      center: Offset(r.left + r.width / 2, bottom - 1),
      width: r.width * 0.62,
      height: 2,
    );
    final linePaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
      ..shader = const LinearGradient(
        colors: [
          Color(0x00BFD1E6),
          Color(0x80BFD1E6),
          Color(0x80BFD1E6),
          Color(0x00BFD1E6),
        ],
      ).createShader(lineRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(lineRect, const Radius.circular(999)),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
