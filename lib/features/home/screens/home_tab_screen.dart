import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/assets.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_bottom_nav_bar.dart';
import 'package:flutter_bloc_project_starter/features/home/cubit/home_cubit.dart';
import 'package:flutter_bloc_project_starter/features/home/cubit/home_state.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';

class HomeTabScreen extends StatelessWidget {
  const HomeTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final reservedBottom = AppBottomNavBar.reservedHeight(context);
    final screenH = MediaQuery.sizeOf(context).height;
    // Keep the card below the nav bar, but avoid leaving a huge empty gap on taller screens.
    final cardMaxH = math.max(450.0, screenH * 0.69);
    final bottomGap = reservedBottom * 0.35;
    const topBarHeight = 44.0;

    return Scaffold(
      backgroundColor: appBackground,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final availableForCard = constraints.maxHeight - topBarHeight - 18 - bottomGap;
                  final cardH = math.min(cardMaxH, math.max(320.0, availableForCard));

                  return Column(
                    children: [
                      const _TopDateBar(
                        dateLabel: 'Saturday\n7 September, 2019',
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: cardH,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x10000000),
                                blurRadius: 14,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: BlocBuilder<HomeCubit, HomeState>(
                            builder: (context, state) {
                              if (state.isLoading) {
                                return const Center(child: CircularProgressIndicator());
                              }

                              if (state.records.isEmpty) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        glassOfWater,
                                        width: 160,
                                        fit: BoxFit.contain,
                                        filterQuality: FilterQuality.high,
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        'No drinks added\ntoday',
                                        textAlign: TextAlign.center,
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.35),
                                          height: 1.2,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              return LayoutBuilder(
                                builder: (context, constraints) {
                                  return SizedBox(
                                    height: constraints.maxHeight,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          Text(
                                            'done',
                                            textAlign: TextAlign.center,
                                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45),
                                                ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            '${state.totalMl}',
                                            textAlign: TextAlign.center,
                                            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'of ${state.dailyLimitMl} ml',
                                            textAlign: TextAlign.center,
                                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                                                ),
                                          ),
                                          const SizedBox(height: 14),
                                          Text(
                                            "Today's drinks",
                                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          const SizedBox(height: 8),
                                          Expanded(
                                            child: ListView.separated(
                                              itemCount: state.records.length,
                                              separatorBuilder: (_, __) => Divider(
                                                height: 1,
                                                color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.22),
                                              ),
                                              itemBuilder: (context, index) {
                                                final r = state.records[index];
                                                final hh = r.timestamp.hour.toString().padLeft(2, '0');
                                                final mm = r.timestamp.minute.toString().padLeft(2, '0');
                                                return Padding(
                                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                                  child: Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          'Water',
                                                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                                                fontWeight: FontWeight.w600,
                                                              ),
                                                        ),
                                                      ),
                                                      Text(
                                                        '$hh:$mm',
                                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                                                            ),
                                                      ),
                                                      const SizedBox(width: 12),
                                                      Text(
                                                        '${r.milliliters} ml',
                                                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                                              fontWeight: FontWeight.w700,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ),
                      SizedBox(height: bottomGap),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopDateBar extends StatelessWidget {
  const _TopDateBar({required this.dateLabel});

  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _RoundIconButton(
          icon: Icons.chevron_left,
          onTap: () {},
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0F000000),
                  blurRadius: 14,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Text(
              dateLabel,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    height: 1.1,
                  ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        _RoundIconButton(
          icon: Icons.chevron_right,
          onTap: () {},
        ),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
          ),
        ),
      ),
    );
  }
}

