import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/services/analytics_service.dart';
import 'package:flutter_bloc_project_starter/common/widgets/account_signing_out_overlay.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_bottom_nav_bar.dart';
import 'package:flutter_bloc_project_starter/features/account/screens/account_screen.dart';
import 'package:flutter_bloc_project_starter/features/home/cubit/home_cubit.dart';
import 'package:flutter_bloc_project_starter/features/home/screens/home_tab_screen.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/add_water_bottom_sheet.dart'
    show showAddWaterBottomSheet;
import 'package:flutter_bloc_project_starter/features/main_nav/cubit/main_nav_cubit.dart';
import 'package:flutter_bloc_project_starter/features/statistics/cubit/statistics_cubit.dart';
import 'package:flutter_bloc_project_starter/features/statistics/screens/statistics_screen.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/reminder_scheduler_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    this.initialTab = MainTab.home,
  });

  final MainTab initialTab;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => MainNavCubit(initialTab: initialTab)),
        BlocProvider(
          create: (_) => HomeCubit(
            firestoreService: InjectorModule.locator<FirestoreService>(),
            analytics: InjectorModule.locator<AnalyticsService>(),
            reminderScheduler:
                InjectorModule.locator<ReminderSchedulerService>(),
          ),
        ),
        BlocProvider(
          create: (_) => StatisticsCubit(
            firestoreService: InjectorModule.locator<FirestoreService>(),
          ),
        ),
      ],
      child: BlocBuilder<MainNavCubit, MainNavState>(
        builder: (context, state) {
          return Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: SafeArea(
                    bottom: false,
                    child: Stack(
                      children: [
                        IndexedStack(
                          index: state.tab.index,
                          children: const [
                            StatisticsScreen(embedInMainShell: true),
                            HomeTabScreen(),
                            AccountScreen(),
                          ],
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: AppBottomNavBar(
                            currentTab: state.tab,
                            onSelectTab: (tab) =>
                                context.read<MainNavCubit>().select(tab),
                            onTapAdd: () {
                              final navCubit = context.read<MainNavCubit>();
                              if (navCubit.state.tab != MainTab.home) {
                                navCubit.select(MainTab.home);
                                return;
                              }

                              showAddWaterBottomSheet(context);
                            },
                            onLongPressAdd: () => context
                                .read<MainNavCubit>()
                                .showAddComingSoon(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (state.accountSigningOutMask)
                  const AccountSigningOutOverlay(),
              ],
            ),
          );
        },
      ),
    );
  }
}
