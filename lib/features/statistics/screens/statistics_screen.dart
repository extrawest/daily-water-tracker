import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_loader.dart';
import 'package:flutter_bloc_project_starter/features/statistics/cubit/statistics_cubit.dart';
import 'package:flutter_bloc_project_starter/features/statistics/cubit/statistics_state.dart';
import 'package:flutter_bloc_project_starter/features/statistics/widgets/statistics_goals_met_card.dart';
import 'package:flutter_bloc_project_starter/features/statistics/widgets/statistics_weekly_avg_card.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';

/// Weekly summary + placeholder for bar chart (phase 2).
///
/// Expects [BlocProvider<StatisticsCubit>] above ([HomeScreen] or `/statistics` route).
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _StatisticsBody();
  }
}

class _StatisticsBody extends StatelessWidget {
  const _StatisticsBody();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StatisticsCubit, StatisticsState>(
      listenWhen: (prev, next) =>
          next is StatisticsLoading || next is StatisticsLoaded || next is StatisticsFailure,
      listener: (context, state) {
        if (state is StatisticsLoading) {
          AppLoader.show(context, message: 'Loading statistics…');
        } else if (AppLoader.isShowing) {
          AppLoader.hide();
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: appBackground,
          appBar: AppBar(
            backgroundColor: appBackground,
            elevation: 0,
            scrolledUnderElevation: 0,
            surfaceTintColor: Colors.transparent,
            shadowColor: Colors.transparent,
            centerTitle: false,
            title: const Text(
              'Statistics',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: brandBlue,
              onRefresh: () => context.read<StatisticsCubit>().load(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                          child: _StatisticsContent(state: state),
                        ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 88)),
                ],
              ),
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
            onPressed: () => context.read<StatisticsCubit>().load(),
            child: const Text('Retry'),
          ),
        ],
      );
    }

    if (state is StatisticsLoaded) {
      final s = (state as StatisticsLoaded).summary;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: StatisticsWeeklyAvgCard(weeklyAverageMl: s.weeklyAverageMl)),
                const SizedBox(width: 12),
                Expanded(
                  child: StatisticsGoalsMetCard(
                    goalsMetDays: s.goalsMetDays,
                    periodDays: s.periodDays,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Center(
            child: Text(
              'Weekly Chart coming soon',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.42),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    }

    return const SizedBox(height: 200);
  }
}
