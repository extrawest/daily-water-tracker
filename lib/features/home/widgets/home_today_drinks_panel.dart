import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/home_date_bar.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/micro_faux_bold_text.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/water_progress_indicator.dart';
import 'package:flutter_bloc_project_starter/firebase/models/drink_type.dart';
import 'package:flutter_bloc_project_starter/firebase/models/water_record_model.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

/// Asset paths for custom SVG art (`assets/svgs/`).
const String _kTodayDrinksInfoSvg = 'assets/svgs/info.svg';

String _todayDrinksRowSvgPath(DrinkType type) => switch (type) {
      DrinkType.water => 'assets/svgs/water.svg',
      DrinkType.coffee => 'assets/svgs/coffee.svg',
      DrinkType.greenTea => 'assets/svgs/tea.svg',
      DrinkType.milk => 'assets/svgs/milk.svg',
    };

const double _kDrinkRowSvgSize = 28;

/// Horizontal divider matching the date-bar tapered rule palette (`#AEBDCA` family):
/// slightly thinner, softer “bloom” at the sides, and more transparent than the date pill rule.
class HomeDrinksListDivider extends StatelessWidget {
  const HomeDrinksListDivider({super.key});

  static const double _height = 0.95;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      width: double.infinity,
      child: CustomPaint(
        painter: _HorizontalTaperedDividerPainter(),
      ),
    );
  }
}

/// Same gradient philosophy as [_TaperedVerticalDividerPainter] in [home_date_bar.dart], axis flipped.
class _HorizontalTaperedDividerPainter extends CustomPainter {
  _HorizontalTaperedDividerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width * 0.995;
    final left = (size.width - w) / 2;
    const t = _HorizontalRulePainter.lineThickness;
    final rect = Rect.fromLTWH(
      left,
      (size.height - t) / 2,
      w,
      t,
    );

    final rrect = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(_HorizontalRulePainter.lineThickness / 2),
    );

    // Softer, more “faded” line: lower peak alpha + wider transparent shoulders.
    final shader = const LinearGradient(
      colors: [
        Color(0x00AEBDCA),
        Color(0x1AAEBDCA),
        Color(0x3AAEBDCA),
        Color(0x4AAEBDCA),
        Color(0x3AAEBDCA),
        Color(0x1AAEBDCA),
        Color(0x00AEBDCA),
      ],
      stops: [0.0, 0.10, 0.22, 0.5, 0.78, 0.90, 1.0],
    ).createShader(rect);

    canvas.drawRRect(rrect, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HorizontalRulePainter {
  static const double lineThickness = 0.72;
}

String formatCoefficientUi(double c) {
  final rounded = (c * 100).round() / 100;
  final s = rounded.toStringAsFixed(2);
  if (s.endsWith('00')) return rounded.toStringAsFixed(1);
  if (s.endsWith('0')) return s.substring(0, s.length - 1);
  return s;
}

/// Scrollable “Today's drinks” block: header + rows (chronological).
class HomeTodayDrinksPanel extends StatelessWidget {
  const HomeTodayDrinksPanel({
    super.key,
    required this.records,
  });

  final List<WaterRecordModel> records;

  static const Color _muted = WaterProgressIndicator.labelMuted;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final timeFormat = DateFormat('HH:mm', locale);

    final sorted = List<WaterRecordModel>.from(records)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w900,
          color: const Color(0xFF163A5E),
          letterSpacing: -0.25,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, right: 2, bottom: 12),
          child: Row(
            children: [
              Expanded(
                child: MicroFauxBoldText(
                  text: "Today's drinks:",
                  style: titleStyle,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                icon: SvgPicture.asset(
                  _kTodayDrinksInfoSvg,
                  width: 22,
                  height: 22,
                  excludeFromSemantics: true,
                ),
                onPressed: () {},
                tooltip: 'Info',
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: sorted.length,
            separatorBuilder: (_, _) => const Padding(
              padding: EdgeInsets.symmetric(vertical: 3),
              child: HomeDrinksListDivider(),
            ),
            itemBuilder: (context, index) {
              final r = sorted[index];
              return _DrinkRow(
                record: r,
                timeLabel: timeFormat.format(r.timestamp),
                coeffLabel: formatCoefficientUi(r.coefficient),
                mutedColor: _muted.withValues(alpha: 0.95),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DrinkRow extends StatelessWidget {
  const _DrinkRow({
    required this.record,
    required this.timeLabel,
    required this.coeffLabel,
    required this.mutedColor,
  });

  final WaterRecordModel record;
  final String timeLabel;
  final String coeffLabel;
  final Color mutedColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final titleStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.15,
        );
    final subtitleStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: mutedColor,
          height: 1.2,
          fontWeight: FontWeight.w900,
        );
    final volumeStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.1,
        );
    final coeffStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: mutedColor,
          height: 1.15,
          fontWeight: FontWeight.w900,
        );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(
            children: [
              SizedBox(
                width: _kDrinkRowSvgSize,
                height: _kDrinkRowSvgSize,
                child: SvgPicture.asset(
                  _todayDrinksRowSvgPath(record.drinkType),
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      record.drinkType.displayLabel,
                      style: titleStyle?.copyWith(color: scheme.onSurface),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      timeLabel,
                      style: subtitleStyle,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${record.volumeMl} ml',
                    style: volumeStyle?.copyWith(color: scheme.onSurface),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'coefficient $coeffLabel',
                    style: coeffStyle,
                  ),
                ],
              ),
              const SizedBox(width: 16),
              const SizedBox(
                height: 22,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: HomeDateBarChevronRight(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
