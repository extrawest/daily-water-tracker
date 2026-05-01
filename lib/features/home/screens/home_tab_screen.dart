import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_bottom_nav_bar.dart';
import 'package:flutter_bloc_project_starter/features/home/cubit/home_cubit.dart';
import 'package:flutter_bloc_project_starter/features/home/cubit/home_state.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/home_date_bar.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/home_water_card_empty.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';
import 'package:intl/intl.dart';

class HomeTabScreen extends StatelessWidget {
  const HomeTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reservedBottom = AppBottomNavBar.reservedHeight(context);
    final screenH = MediaQuery.sizeOf(context).height;
    // Keep the card below the nav bar, but avoid leaving a huge empty gap on taller screens.
    final cardMaxH = math.max(450.0, screenH * 0.69);
    // Reduce the empty space above the nav bar a bit so the card sits lower.
    final bottomGap = reservedBottom * 0.20;
    const topBarHeight = HomeDateBar.preferredHeight;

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
                  // Keep this aligned with the actual gap widget below.
                  const gapBetweenBarAndCard = 28.0;
                  final availableForCard =
                      constraints.maxHeight -
                      topBarHeight -
                      gapBetweenBarAndCard -
                      bottomGap;
                  var cardH = math.min(
                    cardMaxH,
                    math.max(320.0, availableForCard),
                  );
                  // Make the white card a bit shorter (top & bottom) without affecting
                  // other screen elements (date bar / bottom nav sizing).
                  cardH = math.max(300.0, cardH - 28);

                  return Column(
                    children: [
                      const SizedBox(
                        height: HomeDateBar.preferredHeight,
                        child: Center(child: _TopDateBar()),
                      ),
                      // Drop the card slightly so it shrinks “from the top” too.
                      const SizedBox(height: gapBetweenBarAndCard),
                      SizedBox(
                        height: cardH,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0C000000),
                                blurRadius: 12,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: BlocBuilder<HomeCubit, HomeState>(
                            builder: (context, state) {
                              if (state.isLoading) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }

                              if (state.records.isEmpty) {
                                final today = DateTime(
                                  DateTime.now().year,
                                  DateTime.now().month,
                                  DateTime.now().day,
                                );
                                final isViewingToday =
                                    state.selectedDate == today;
                                final emptyTitle = isViewingToday
                                    ? 'No drinks added\ntoday'
                                    : 'No drinks added\nfor this day';
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                  child: HomeWaterCardEmpty(
                                    title: emptyTitle,
                                  ),
                                );
                              }

                              return LayoutBuilder(
                                builder: (context, constraints) {
                                  return SizedBox(
                                    height: constraints.maxHeight,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 18,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Text(
                                            'done',
                                            textAlign: TextAlign.center,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface
                                                      .withValues(alpha: 0.45),
                                                ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            '${state.totalMl}',
                                            textAlign: TextAlign.center,
                                            style: Theme.of(context)
                                                .textTheme
                                                .displaySmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'of ${state.dailyLimitMl} ml',
                                            textAlign: TextAlign.center,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface
                                                      .withValues(alpha: 0.55),
                                                ),
                                          ),
                                          const SizedBox(height: 14),
                                          Text(
                                            "Today's drinks",
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          const SizedBox(height: 8),
                                          Expanded(
                                            child: ListView.separated(
                                              itemCount: state.records.length,
                                              separatorBuilder: (_, _) =>
                                                  Divider(
                                                    height: 1,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .outlineVariant
                                                        .withValues(
                                                          alpha: 0.22,
                                                        ),
                                                  ),
                                              itemBuilder: (context, index) {
                                                final r = state.records[index];
                                                final hh = r.timestamp.hour
                                                    .toString()
                                                    .padLeft(2, '0');
                                                final mm = r.timestamp.minute
                                                    .toString()
                                                    .padLeft(2, '0');
                                                return Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 10,
                                                      ),
                                                  child: Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          'Water',
                                                          style: Theme.of(context)
                                                              .textTheme
                                                              .bodyLarge
                                                              ?.copyWith(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                        ),
                                                      ),
                                                      Text(
                                                        '$hh:$mm',
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodyMedium
                                                            ?.copyWith(
                                                              color:
                                                                  Theme.of(
                                                                        context,
                                                                      )
                                                                      .colorScheme
                                                                      .onSurface
                                                                      .withValues(
                                                                        alpha:
                                                                            0.55,
                                                                      ),
                                                            ),
                                                      ),
                                                      const SizedBox(width: 12),
                                                      Text(
                                                        '${r.milliliters} ml',
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodyLarge
                                                            ?.copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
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
  const _TopDateBar();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (previous, current) =>
          previous.selectedDate != current.selectedDate,
      builder: (context, state) {
        final locale = Localizations.localeOf(context).toString();
        final weekdayLine = DateFormat(
          'EEEE',
          locale,
        ).format(state.selectedDate);
        final dateLine = DateFormat(
          'd MMMM, y',
          locale,
        ).format(state.selectedDate);
        final cubit = context.read<HomeCubit>();

        return HomeDateBar(
          weekdayLine: weekdayLine,
          dateLine: dateLine,
          onOpenCalendar: () => _openDayPicker(context),
          onPreviousDay: cubit.goToPreviousCalendarDay,
          onNextDay: cubit.goToNextCalendarDay,
          canGoNext: cubit.canGoToNextCalendarDay,
        );
      },
    );
  }

  static Future<void> _openDayPicker(BuildContext context) async {
    final cubit = context.read<HomeCubit>();
    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    final picked = await showDatePicker(
      context: context,
      initialDate: cubit.state.selectedDate,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (picked == null || !context.mounted) return;
    cubit.selectCalendarDay(picked);
  }
}
