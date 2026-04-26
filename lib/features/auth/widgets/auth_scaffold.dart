import 'dart:math' as math;

import 'package:flutter/material.dart';

class AuthScaffold extends StatelessWidget {
  final Widget child;
  final String? title;
  final String? subtitle;

  const AuthScaffold({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: _AuthBackground()),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      _Header(
                        title: title,
                        subtitle: subtitle,
                        foreground: scheme.onSurface,
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOut,
                          opacity: 1,
                          child: child,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final Color foreground;

  const _Header({
    required this.title,
    required this.subtitle,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final t = title;
    final s = subtitle;

    if (t == null && s == null) return const SizedBox.shrink();

    return Column(
      children: [
        if (t != null)
          Text(
            t,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: foreground,
            ),
          ),
        if (s != null) ...[
          const SizedBox(height: 6),
          Text(
            s,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: foreground.withValues(alpha: 0.72),
              height: 1.2,
            ),
          ),
        ],
      ],
    );
  }
}

class _AuthBackground extends StatelessWidget {
  const _AuthBackground();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(const Color(0xFF4AA3FF), const Color(0xFF2D7CFF), t)!,
                Color.lerp(const Color(0xFF91D7FF), const Color(0xFF64B5FF), t)!,
                scheme.surface,
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
          ),
          child: CustomPaint(
            painter: _BubblesPainter(progress: t),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}

class _BubblesPainter extends CustomPainter {
  final double progress;

  const _BubblesPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final baseAlpha = (0.10 * progress).clamp(0.0, 0.10);
    final bubbleColor = const Color(0xFFFFFFFF).withValues(alpha: baseAlpha);

    void bubble(double x, double y, double r, double a) {
      paint.color = bubbleColor.withValues(alpha: (baseAlpha * a).clamp(0.0, 0.12));
      canvas.drawCircle(
        Offset(size.width * x, size.height * y),
        math.min(size.width, size.height) * r,
        paint,
      );
    }

    bubble(0.15, 0.18, 0.09, 1.0);
    bubble(0.85, 0.22, 0.12, 0.85);
    bubble(0.28, 0.72, 0.16, 0.55);
    bubble(0.78, 0.78, 0.10, 0.65);
  }

  @override
  bool shouldRepaint(covariant _BubblesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
