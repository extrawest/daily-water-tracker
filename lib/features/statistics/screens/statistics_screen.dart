import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_bottom_nav_bar.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_loader.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_screen_title.dart';
import 'package:flutter_bloc_project_starter/features/statistics/cubit/statistics_cubit.dart';
import 'package:flutter_bloc_project_starter/features/statistics/cubit/statistics_state.dart';
import 'package:flutter_bloc_project_starter/features/statistics/widgets/statistics_intake_breakdown_card.dart';
import 'package:flutter_bloc_project_starter/features/statistics/widgets/statistics_weekly_activity_card.dart';
import 'package:flutter_bloc_project_starter/features/statistics/widgets/statistics_weekly_insights_card.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';

/// Weekly activity, intake breakdown, and insights.
///
/// When shown inside [HomeScreen] tabs, pass [embedInMainShell] so content clears the
/// floating [AppBottomNavBar]. Standalone routes (e.g. GoRouter) keep the default `false`.
///
/// Expects [BlocProvider<StatisticsCubit>] above ([HomeScreen] or `/statistics` route).
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key, this.embedInMainShell = false});

  /// `true` when this screen sits above [AppBottomNavBar] in the main shell.
  final bool embedInMainShell;

  @override
  Widget build(BuildContext context) {
    return _StatisticsBody(embedInMainShell: embedInMainShell);
  }
}

class _StatisticsBody extends StatelessWidget {
  const _StatisticsBody({required this.embedInMainShell});

  final bool embedInMainShell;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StatisticsCubit, StatisticsState>(
      listenWhen: (prev, next) =>
          next is StatisticsLoading ||
          next is StatisticsLoaded ||
          next is StatisticsFailure,
      listener: (context, state) {
        if (state is StatisticsLoading) {
          AppLoader.show(context, message: 'Loading statistics…');
        } else if (AppLoader.isShowing) {
          AppLoader.hide();
        }
      },
      builder: (context, state) {
        final bottomPad = embedInMainShell
            ? AppBottomNavBar.reservedHeight(context) + 12
            : MediaQuery.paddingOf(context).bottom + 20;

        return Scaffold(
          backgroundColor: appBackground,
          body: SafeArea(
            bottom: false,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      children: [
                        const Padding(
                          padding: EdgeInsets.fromLTRB(20, 2, 20, 10),
                          child: SizedBox(
                            height: 44,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                AppScreenTitle(
                                  title: 'Statistics',
                                  centered: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return RefreshIndicator(
                                color: brandBlue,
                                onRefresh: () =>
                                    context.read<StatisticsCubit>().refresh(),
                                child: SingleChildScrollView(
                                  physics: const BouncingScrollPhysics(
                                    parent: AlwaysScrollableScrollPhysics(),
                                  ),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minHeight: constraints.maxHeight,
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        20,
                                        0,
                                        20,
                                        bottomPad,
                                      ),
                                      child: _StatisticsContent(state: state),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatisticsContent extends StatelessWidget {
  const _StatisticsContent({required this.state});

  final StatisticsState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (state is StatisticsFailure) {
      final msg = (state as StatisticsFailure).message;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            msg,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => context.read<StatisticsCubit>().refresh(),
            child: const Text('Retry'),
          ),
        ],
      );
    }

    if (state is StatisticsLoaded) {
      final loaded = state as StatisticsLoaded;
      final s = loaded.weekData;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StatisticsWeeklyActivityCard(weekData: s),
          const SizedBox(height: 14),
          StatisticsIntakeBreakdownCard(rows: loaded.intakeBreakdown),
          const SizedBox(height: 12),
          StatisticsWeeklyInsightsCard(insights: loaded.weeklyInsights),
        ],
      );
    }

    return const SizedBox(height: 200);
  }
}
