import 'package:flutter/material.dart';

/// Design tokens for the home date pill (light reference).
const Color _kDateBarNavy = Color(0xFF163A5E);

/// Enabled nav arrows / interactive accent — same as date bar triangles when tappable.
const Color kHomeDateBarInteractiveAccent = Color(0xFF7A93AD);

const Color _kDateBarIcon = kHomeDateBarInteractiveAccent;
const Color _kDateBarIconDisabled = Color(0x3D7A93AD);

/// Home top date bar: calendar affordance + date copy + prev / divider / next.
class HomeDateBar extends StatelessWidget {
  const HomeDateBar({
    super.key,
    required this.weekdayLine,
    required this.dateLine,
    required this.onOpenCalendar,
    required this.onPreviousDay,
    required this.onNextDay,
    required this.canGoNext,
  });

  final String weekdayLine;
  final String dateLine;
  final VoidCallback onOpenCalendar;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;
  final bool canGoNext;

  /// Matches vertical space reserved in [HomeTabScreen] layout math.
  static const double preferredHeight = 66;

  static const BorderRadius _barRadius = BorderRadius.all(Radius.circular(22));
  static const List<BoxShadow> _shadow = <BoxShadow>[
    BoxShadow(
      color: Color(0x0C000000),
      blurRadius: 12,
      offset: Offset(0, 6),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      label: 'Selected day $weekdayLine $dateLine',
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: _barRadius,
          boxShadow: _shadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          clipBehavior: Clip.antiAlias,
          borderRadius: _barRadius,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 7, 4, 7),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    label: 'Choose date',
                    child: InkWell(
                      onTap: onOpenCalendar,
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 3, 10, 3),
                        child: Row(
                          children: [
                            const _SolidTriangle(
                              kind: _TriangleKind.down,
                              size: Size(10, 6),
                              color: _kDateBarIcon,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    weekdayLine,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelMedium?.copyWith(
                                      fontSize: 13,
                                      height: 1.1,
                                      fontWeight: FontWeight.w700,
                                      color: _kDateBarNavy,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    dateLine,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontSize: 15.5,
                                      height: 1.1,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.2,
                                      color: _kDateBarNavy,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                _NavArrow(
                  pointLeft: true,
                  tooltip: 'Previous day',
                  onPressed: onPreviousDay,
                ),
                const _TaperedVerticalDivider(),
                _NavArrow(
                  pointLeft: false,
                  tooltip: 'Next day',
                  onPressed: canGoNext ? onNextDay : null,
                ),
                const SizedBox(width: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavArrow extends StatelessWidget {
  const _NavArrow({
    required this.pointLeft,
    required this.tooltip,
    required this.onPressed,
  });

  final bool pointLeft;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final color = enabled ? _kDateBarIcon : _kDateBarIconDisabled;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: _SolidTriangle(
                kind: pointLeft ? _TriangleKind.left : _TriangleKind.right,
                size: pointLeft ? const Size(7, 11) : const Size(7, 11),
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _TriangleKind { down, left, right }

class _SolidTriangle extends StatelessWidget {
  const _SolidTriangle({
    required this.kind,
    required this.size,
    required this.color,
  });

  final _TriangleKind kind;
  final Size size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: size,
      painter: _SolidTrianglePainter(kind: kind, color: color),
    );
  }
}

class _SolidTrianglePainter extends CustomPainter {
  _SolidTrianglePainter({required this.kind, required this.color});

  final _TriangleKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    switch (kind) {
      case _TriangleKind.down:
        path
          ..moveTo(0, 0)
          ..lineTo(size.width * 0.5, size.height)
          ..lineTo(size.width, 0)
          ..close();
      case _TriangleKind.left:
        path
          ..moveTo(size.width, 0)
          ..lineTo(0, size.height * 0.5)
          ..lineTo(size.width, size.height)
          ..close();
      case _TriangleKind.right:
        path
          ..moveTo(0, 0)
          ..lineTo(size.width, size.height * 0.5)
          ..lineTo(0, size.height)
          ..close();
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SolidTrianglePainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.color != color;
  }
}

/// Vertical rule with soft alpha falloff at top and bottom (not a hard 1px line).
class _TaperedVerticalDivider extends StatelessWidget {
  const _TaperedVerticalDivider();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 14,
      height: 58,
      child: CustomPaint(
        painter: _TaperedVerticalDividerPainter(),
      ),
    );
  }
}

class _TaperedVerticalDividerPainter extends CustomPainter {
  const _TaperedVerticalDividerPainter();

  static const double _lineWidth = 1.1;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height * 0.99;
    final top = (size.height - h) / 2;
    final rect = Rect.fromLTWH(
      (size.width - _lineWidth) / 2,
      top,
      _lineWidth,
      h,
    );

    final rrect = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(_lineWidth / 2),
    );

    final shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0x00AEBDCA),
        Color(0x66AEBDCA),
        Color(0xE8AEBDCA),
        Color(0xE8AEBDCA),
        Color(0x66AEBDCA),
        Color(0x00AEBDCA),
      ],
      stops: [0.0, 0.12, 0.22, 0.78, 0.88, 1.0],
    ).createShader(rect);

    canvas.drawRRect(rrect, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Right-pointing chevron: same geometry and color as enabled “next day” in [HomeDateBar].
class HomeDateBarChevronRight extends StatelessWidget {
  const HomeDateBarChevronRight({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SolidTriangle(
      kind: _TriangleKind.right,
      size: Size(7, 11),
      color: kHomeDateBarInteractiveAccent,
    );
  }
}
