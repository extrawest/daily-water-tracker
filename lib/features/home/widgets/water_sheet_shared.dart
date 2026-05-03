import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/drink_type_svgs.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/water_progress_indicator.dart';
import 'package:flutter_bloc_project_starter/firebase/models/drink_type.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Card surfaces inside water-related bottom sheets.
const Color kWaterSheetCardBg = Color(0xFFF8FAFC);

const double kWaterSheetCardRadius = 24;

Color waterSheetHydrationLineColor(DrinkType type) {
  switch (type) {
    case DrinkType.water:
      return WaterProgressIndicator.gradientMid;
    case DrinkType.coffee:
      return const Color(0xFFB07A4A);
    case DrinkType.greenTea:
      return const Color(0xFF7CB342);
    case DrinkType.milk:
      return const Color(0xFF7EB8E8);
  }
}

class WaterSheetHandle extends StatelessWidget {
  const WaterSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    const muted = WaterProgressIndicator.labelMuted;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: muted.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

/// Vertical chip: icon + label; selected uses [WaterProgressIndicator.gradientTailSoft].
class WaterDrinkChoiceChip extends StatelessWidget {
  const WaterDrinkChoiceChip({
    super.key,
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final DrinkType type;
  final bool selected;
  final VoidCallback onTap;

  static const double _kChipRadius = 18;
  static const double _iconSize = 32;

  @override
  Widget build(BuildContext context) {
    const muted = WaterProgressIndicator.labelMuted;

    final svg = SvgPicture.asset(
      drinkTypeRowSvgAsset(type),
      width: _iconSize,
      height: _iconSize,
      excludeFromSemantics: true,
    );

    final iconChild = selected
        ? ColorFiltered(
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            child: svg,
          )
        : ColorFiltered(
            colorFilter: ColorFilter.mode(
              muted.withValues(alpha: 0.65),
              BlendMode.srcIn,
            ),
            child: svg,
          );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_kChipRadius),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
          decoration: BoxDecoration(
            color: selected ? WaterProgressIndicator.gradientTailSoft : Colors.white,
            borderRadius: BorderRadius.circular(_kChipRadius),
            border: Border.all(
              color: selected
                  ? Colors.white.withValues(alpha: 0.22)
                  : const Color(0xFFE2E8EF),
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: WaterProgressIndicator.gradientTailSoft
                          .withValues(alpha: 0.42),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: _iconSize, child: Center(child: iconChild)),
              const SizedBox(height: 6),
              Text(
                type.displayLabel,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      height: 1.2,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      letterSpacing: -0.05,
                      color: selected ? Colors.white : muted,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WaterSpringStepButton extends StatefulWidget {
  const WaterSpringStepButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.enabled,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  @override
  State<WaterSpringStepButton> createState() => _WaterSpringStepButtonState();
}

class _WaterSpringStepButtonState extends State<WaterSpringStepButton> {
  bool _pressed = false;

  Future<void> _runTap() async {
    if (!widget.enabled) return;
    setState(() => _pressed = true);
    widget.onTap();
    await Future<void>.delayed(const Duration(milliseconds: 110));
    if (mounted) setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) {
    const graphite = WaterProgressIndicator.valueGraphite;
    const muted = WaterProgressIndicator.labelMuted;

    return AnimatedScale(
      scale: _pressed ? 0.9 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutBack,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.enabled ? _runTap : null,
          customBorder: const CircleBorder(),
          child: Ink(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFEEF2F7),
              border: Border.all(
                color: muted.withValues(alpha: 0.22),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              widget.icon,
              size: 28,
              color: widget.enabled
                  ? graphite
                  : graphite.withValues(alpha: 0.35),
            ),
          ),
        ),
      ),
    );
  }
}

class WaterCapsuleButton extends StatelessWidget {
  const WaterCapsuleButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.enabled,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool enabled;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    const graphite = WaterProgressIndicator.valueGraphite;
    const muted = WaterProgressIndicator.labelMuted;

    final borderColor = selected
        ? WaterProgressIndicator.gradientTailSoft.withValues(alpha: 0.55)
        : muted.withValues(alpha: enabled ? 0.32 : 0.16);

    final bg = selected
        ? WaterProgressIndicator.gradientTailSoft.withValues(alpha: 0.12)
        : Colors.white;

    final textColor = selected
        ? WaterProgressIndicator.gradientHeadDeep
        : (enabled ? graphite : graphite.withValues(alpha: 0.38));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: borderColor),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
          ),
        ),
      ),
    );
  }
}

class WaterGradientCtaButton extends StatelessWidget {
  const WaterGradientCtaButton({
    super.key,
    required this.enabled,
    required this.busy,
    required this.onTap,
    required this.label,
  });

  final bool enabled;
  final bool busy;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final canInteract = enabled && !busy;

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: canInteract ? onTap : null,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [
                  WaterProgressIndicator.gradientMid,
                  WaterProgressIndicator.gradientHeadDeep,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: WaterProgressIndicator.gradientHeadDeep.withValues(alpha: 0.38),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: busy
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      label,
                      style: theme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.05,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
