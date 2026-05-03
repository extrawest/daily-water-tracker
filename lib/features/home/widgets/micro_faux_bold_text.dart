import 'package:flutter/material.dart';

/// Bolder than [FontWeight.w900]: duplicate strokes at ±[strokeDx] (logical px).
/// Shared by “Today's drinks:” and the home date pill lines.
class MicroFauxBoldText extends StatelessWidget {
  const MicroFauxBoldText({
    super.key,
    required this.text,
    required this.style,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
    this.textAlign,
    this.strokeDx = 0.15,
    this.stackAlignment = Alignment.centerLeft,
  });

  final String text;
  final TextStyle? style;
  final int maxLines;
  final TextOverflow overflow;
  final TextAlign? textAlign;
  final double strokeDx;
  final Alignment stackAlignment;

  @override
  Widget build(BuildContext context) {
    final s = style ?? const TextStyle();
    Text layer() => Text(
          text,
          style: s,
          maxLines: maxLines,
          overflow: overflow,
          textAlign: textAlign,
        );
    final dx = strokeDx;
    return Stack(
      clipBehavior: Clip.none,
      alignment: stackAlignment,
      children: [
        ExcludeSemantics(
          child: Transform.translate(
            offset: Offset(-dx, 0),
            child: layer(),
          ),
        ),
        ExcludeSemantics(
          child: Transform.translate(
            offset: Offset(dx, 0),
            child: layer(),
          ),
        ),
        layer(),
      ],
    );
  }
}
