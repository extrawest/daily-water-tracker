import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Pixel-aligned circular water progress: wide track “groove” + narrower gradient arc.
class WaterProgressIndicator extends StatefulWidget {
  const WaterProgressIndicator({
    super.key,
    required this.currentAmount,
    required this.goalAmount,
    this.trackStrokeWidth = 58,
    this.progressStrokeWidth = 35,
    this.animationDuration = const Duration(milliseconds: 1150),
  });

  final int currentAmount;
  final int goalAmount;

  final double trackStrokeWidth;
  final double progressStrokeWidth;
  final Duration animationDuration;

  static const Color trackColor = Color(0xFFF0F4F8);

  static const Color gradientTailSoft = Color(0xFF6AB6FF);
  static const Color gradientMid = Color(0xFF2D86E1);
  static const Color gradientHeadDeep = Color(0xFF107AF4);

  static const Color labelMuted = Color(0xFF9EADBD);
  static const Color valueGraphite = Color(0xFF2C3E50);

  @override
  State<WaterProgressIndicator> createState() => _WaterProgressIndicatorState();
}

class _WaterProgressIndicatorState extends State<WaterProgressIndicator> {
  double _tweenBegin = 0;
  double _tweenEnd = 0;
  int _animationGeneration = 0;

  double _progressRatio() {
    if (widget.goalAmount <= 0) return 0;
    return (widget.currentAmount / widget.goalAmount).clamp(0.0, 2.0);
  }

  @override
  void initState() {
    super.initState();
    _tweenEnd = _progressRatio();
    _tweenBegin = 0;
  }

  @override
  void didUpdateWidget(WaterProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentAmount == oldWidget.currentAmount &&
        widget.goalAmount == oldWidget.goalAmount) {
      return;
    }
    _tweenBegin = _tweenEnd;
    _tweenEnd = _progressRatio();
    _animationGeneration++;
  }

  @override
  Widget build(BuildContext context) {
    final maxStroke = math.max(
      widget.trackStrokeWidth,
      widget.progressStrokeWidth,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth, constraints.maxHeight);
        return SizedBox(
          width: side,
          height: side,
          child: TweenAnimationBuilder<double>(
            key: ValueKey<int>(_animationGeneration),
            duration: widget.animationDuration,
            curve: Curves.easeInOutCubic,
            tween: Tween<double>(begin: _tweenBegin, end: _tweenEnd),
            builder: (context, animatedProgress, child) {
              return Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  CustomPaint(
                    size: Size(side, side),
                    painter: _GrooveWaterRingPainter(
                      progress: animatedProgress,
                      trackStrokeWidth: widget.trackStrokeWidth,
                      progressStrokeWidth: widget.progressStrokeWidth,
                      layoutMargin: maxStroke / 2,
                    ),
                  ),
                  child!,
                ],
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'done',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                      color: WaterProgressIndicator.labelMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${widget.currentAmount}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 50,
                      height: 1.02,
                      fontWeight: FontWeight.w100,
                      letterSpacing: -0.5,
                      color: WaterProgressIndicator.valueGraphite,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'of ${widget.goalAmount} ml',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.25,
                      fontWeight: FontWeight.w900,
                      color: WaterProgressIndicator.labelMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GrooveWaterRingPainter extends CustomPainter {
  _GrooveWaterRingPainter({
    required this.progress,
    required this.trackStrokeWidth,
    required this.progressStrokeWidth,
    required this.layoutMargin,
  });

  final double progress;
  final double trackStrokeWidth;
  final double progressStrokeWidth;
  final double layoutMargin;

  static const double _startAngle = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - layoutMargin;
    if (radius <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);

    _paintTrack(canvas, rect);
    _paintProgress(canvas, center, rect, radius);
  }

  void _paintTrack(Canvas canvas, Rect rect) {
    final shadowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(5.0, trackStrokeWidth * 0.14)
      ..color = const Color(0x10000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    canvas.drawArc(rect, 0.03, 2 * math.pi - 0.06, false, shadowPaint);

    final trackPaint = Paint()
      ..color = WaterProgressIndicator.trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = trackStrokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, 2 * math.pi, false, trackPaint);
  }

  void _paintProgress(Canvas canvas, Offset center, Rect rect, double radius) {
    if (progress <= 0) return;

    final double lap1Progress = progress.clamp(0.0, 1.0);

    const double startCutAngle = 0.018;

    final double visualLap1Progress = math.pow(lap1Progress, 0.71).toDouble();

    final double sweepAngle1 = progress >= 1.0
        ? 2 * math.pi - startCutAngle
        : 2 * math.pi * visualLap1Progress;

    final shaderRect = Rect.fromCircle(center: center, radius: radius * 1.25);
    final gradientShader = const SweepGradient(
      colors: [
        WaterProgressIndicator.gradientTailSoft,
        WaterProgressIndicator.gradientMid,
        WaterProgressIndicator.gradientHeadDeep,
      ],
      stops: [0.0, 0.5, 1.0],
      transform: GradientRotation(_startAngle),
    ).createShader(shaderRect);

    final arcPaint1 = Paint()
      ..shader = gradientShader
      ..style = PaintingStyle.stroke
      ..strokeWidth = progressStrokeWidth
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(
      rect,
      progress >= 1.0 ? _startAngle + startCutAngle : _startAngle,
      sweepAngle1,
      false,
      arcPaint1,
    );

    if (progress < 1.0) {
      final startOffset = Offset(
        center.dx + radius * math.cos(_startAngle),
        center.dy + radius * math.sin(_startAngle),
      );

      canvas.drawCircle(
        startOffset,
        progressStrokeWidth / 2,
        Paint()..color = WaterProgressIndicator.gradientTailSoft,
      );

      Color endColor;
      if (visualLap1Progress <= 0.5) {
        endColor = Color.lerp(
          WaterProgressIndicator.gradientTailSoft,
          WaterProgressIndicator.gradientMid,
          visualLap1Progress * 2,
        )!;
      } else {
        endColor = Color.lerp(
          WaterProgressIndicator.gradientMid,
          WaterProgressIndicator.gradientHeadDeep,
          (visualLap1Progress - 0.5) * 2,
        )!;
      }

      final endAngle1 = _startAngle + sweepAngle1;
      final endOffset1 = Offset(
        center.dx + radius * math.cos(endAngle1),
        center.dy + radius * math.sin(endAngle1),
      );

      canvas.drawCircle(
        endOffset1,
        progressStrokeWidth / 2,
        Paint()..color = endColor,
      );
    }

    if (progress >= 1.0) {
      final double lap2Progress = (progress - 1.0).clamp(0.0, 1.0);
      final double sweepAngle2 = 2 * math.pi * lap2Progress;

      final safeSweep = sweepAngle2 == 0.0 ? 0.001 : sweepAngle2;

      final arcPaint2 = Paint()
        ..color = WaterProgressIndicator.gradientHeadDeep
        ..style = PaintingStyle.stroke
        ..strokeWidth = progressStrokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, _startAngle, safeSweep, false, arcPaint2);
    }
  }

  @override
  bool shouldRepaint(covariant _GrooveWaterRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackStrokeWidth != trackStrokeWidth ||
        oldDelegate.progressStrokeWidth != progressStrokeWidth ||
        oldDelegate.layoutMargin != layoutMargin;
  }
}