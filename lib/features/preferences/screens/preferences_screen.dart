import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/router.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_loader.dart';
import 'package:flutter_bloc_project_starter/common/widgets/dismiss_keyboard_on_tap.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_primary_button.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_snackbar.dart';
import 'package:flutter_bloc_project_starter/features/preferences/cubit/preferences_cubit.dart';
import 'package:flutter_bloc_project_starter/features/preferences/cubit/preferences_state.dart';
import 'package:flutter_bloc_project_starter/features/preferences/widgets/daily_goal_section.dart';
import 'package:flutter_bloc_project_starter/features/preferences/widgets/drink_presets_section.dart';
import 'package:flutter_bloc_project_starter/features/preferences/widgets/reminder_settings_section.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/reminder_scheduler_service.dart';

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  bool _wasSaving = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PreferencesCubit(
        authService: InjectorModule.locator<AuthService>(),
        firestoreService: InjectorModule.locator<FirestoreService>(),
        reminderScheduler: InjectorModule.locator<ReminderSchedulerService>(),
      )..initialize(),
      child: BlocConsumer<PreferencesCubit, PreferencesState>(
        listener: (context, state) {
          if (state is PreferencesLoaded) {
            unawaited(_onPreferencesLoaded(context, state));
          }
        },
        builder: (context, state) {
          final loaded = state is PreferencesLoaded ? state : null;

          return Scaffold(
            backgroundColor: appBackground,
            appBar: AppBar(
              backgroundColor: appBackground,
              elevation: 0,
              scrolledUnderElevation: 0,
              surfaceTintColor: Colors.transparent,
              shadowColor: Colors.transparent,
              centerTitle: true,
              title: const Text(
                'Daily goal',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            body: SafeArea(
              child: DismissKeyboardOnTap(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                    children: [
                      if (loaded == null) ...[
                        const SizedBox(height: 40),
                        const Center(child: CircularProgressIndicator()),
                      ] else ...[
                        DailyGoalSection(
                          dailyGoalMl: loaded.dailyGoalMlDraft,
                          isAutoGoalDraft: loaded.isAutoGoalDraft,
                          onGoalMlChanged: context
                              .read<PreferencesCubit>()
                              .setDailyGoalMl,
                          onAutoGoalChanged: context
                              .read<PreferencesCubit>()
                              .setAutoGoalEnabled,
                        ),
                        const SizedBox(height: 14),
                        const DrinkPresetsSection(),
                        const SizedBox(height: 14),
                        const ReminderSettingsSection(),
                        const SizedBox(height: 18),
                        AppGradientButton(
                          label: 'Save',
                          enabled: !loaded.isSaving,
                          busy: loaded.isSaving,
                          onTap: () => context.read<PreferencesCubit>().save(),
                        ),
                      ],
                    ],
                  ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _onPreferencesLoaded(
    BuildContext context,
    PreferencesLoaded state,
  ) async {
    final justFinished = _wasSaving && !state.isSaving;
    _wasSaving = state.isSaving;

    if (state.isSaving) {
      AppLoader.show(context, message: 'Saving…');
    } else if (AppLoader.isShowing) {
      await AppLoader.hideWithMinimumVisibleDuration();
    }
    if (!context.mounted) return;

    if (state.snackMessage != null) {
      AppSnackBar.showInfo(
        context,
        title: 'Preferences',
        message: state.snackMessage!,
      );
      context.read<PreferencesCubit>().clearSnackMessage();
    }

    if (state.errorMessage != null) {
      AppSnackBar.showError(context, state.errorMessage!);
    }

    if (justFinished && state.errorMessage == null && context.mounted) {
      Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final snackContext = rootNavigatorKey.currentContext;
        if (snackContext == null) return;
        AppSnackBar.showSuccess(
          snackContext,
          title: 'Saved',
          message: 'Preferences saved.',
          dismissAfter: const Duration(seconds: 3),
        );
      });
    }
  }
}
