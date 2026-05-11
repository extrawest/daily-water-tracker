import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/utils/auto_goal_ml.dart';
import 'package:flutter_bloc_project_starter/common/utils/crashlytics.dart';
import 'package:flutter_bloc_project_starter/common/utils/drink_presets_utils.dart';
import 'package:flutter_bloc_project_starter/firebase/models/user_model.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/reminder_scheduler_service.dart';

import 'preferences_state.dart';

class PreferencesCubit extends Cubit<PreferencesState> {
  PreferencesCubit({
    required AuthService authService,
    required FirestoreService firestoreService,
    required ReminderSchedulerService reminderScheduler,
  })  : _authService = authService,
        _firestoreService = firestoreService,
        _reminderScheduler = reminderScheduler,
        super(const PreferencesLoading());

  final AuthService _authService;
  final FirestoreService _firestoreService;
  final ReminderSchedulerService _reminderScheduler;

  StreamSubscription<UserModel?>? _profileSub;

  Future<void> initialize() async {
    await _profileSub?.cancel();
    _profileSub = _firestoreService.watchUserProfile().listen((profile) {
      if (_authService.currentUser == null || profile == null) return;

      final prev = state;
      if (prev is PreferencesLoaded) {
        var autoDraft = prev.isAutoGoalDraft;
        var autoDirty = prev.autoGoalDraftDirty;
        if (!autoDirty && !prev.isSaving) {
          autoDraft = profile.isAutoGoalEnabled;
        }

        var draft = prev.dailyGoalMlDraft;
        final goalDirty = prev.goalDraftDirty;

        if (autoDraft) {
          final w = profile.weightKg;
          if (w != null && w > 0) {
            draft = goalMlFromWeightKg(w);
          } else {
            autoDraft = false;
            autoDirty = true;
          }
        } else if (!goalDirty && !prev.isSaving) {
          draft = profile.dailyGoalMl;
        }

        final presets = !prev.presetsDraftDirty && !prev.isSaving
            ? normalizeDrinkPresetsMl(profile.drinkPresets)
            : prev.drinkPresetsDraft;

        final reminderBlock = !prev.reminderDraftDirty && !prev.isSaving
            ? (
                _reminderUi(profile.reminderIntervalHours),
                profile.quietHoursStart,
                profile.quietHoursEnd,
              )
            : (
                prev.reminderIntervalDraft,
                prev.quietHoursStartDraft,
                prev.quietHoursEndDraft,
              );
        final reminderD = reminderBlock.$1;
        final quietS = reminderBlock.$2;
        final quietE = reminderBlock.$3;

        emit(
          prev.copyWith(
            profile: profile,
            dailyGoalMlDraft: draft,
            isAutoGoalDraft: autoDraft,
            autoGoalDraftDirty: autoDirty,
            goalDraftDirty: goalDirty,
            drinkPresetsDraft: presets,
            presetsDraftDirty: prev.presetsDraftDirty,
            reminderIntervalDraft: reminderD,
            quietHoursStartDraft: quietS,
            quietHoursEndDraft: quietE,
            reminderDraftDirty: prev.reminderDraftDirty,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          PreferencesLoaded(
            profile: profile,
            dailyGoalMlDraft: profile.dailyGoalMl,
            isAutoGoalDraft: profile.isAutoGoalEnabled,
            autoGoalDraftDirty: false,
            goalDraftDirty: false,
            drinkPresetsDraft: normalizeDrinkPresetsMl(profile.drinkPresets),
            presetsDraftDirty: false,
            reminderIntervalDraft: _reminderUi(profile.reminderIntervalHours),
            quietHoursStartDraft: profile.quietHoursStart,
            quietHoursEndDraft: profile.quietHoursEnd,
            reminderDraftDirty: false,
            isSaving: false,
          ),
        );
      }
    });
  }

  static int? _reminderUi(int? h) {
    if (h == null || h <= 0) return null;
    return h;
  }

  void clearSnackMessage() {
    final s = state;
    if (s is PreferencesLoaded && s.snackMessage != null) {
      emit(s.copyWith(snackMessage: null));
    }
  }

  void setDailyGoalMl(int rawMl) {
    final s = state;
    if (s is! PreferencesLoaded || s.isAutoGoalDraft) return;
    emit(
      s.copyWith(
        dailyGoalMlDraft: snapDailyGoalMl(rawMl),
        goalDraftDirty: true,
      ),
    );
  }

  void setAutoGoalEnabled(bool enabled) {
    final s = state;
    if (s is! PreferencesLoaded) return;

    if (!enabled) {
      emit(
        s.copyWith(
          isAutoGoalDraft: false,
          autoGoalDraftDirty: true,
        ),
      );
      return;
    }

    final w = s.profile.weightKg;
    if (w == null || w <= 0) {
      emit(
        s.copyWith(
          snackMessage: 'Please set your weight in My Profile first.',
        ),
      );
      return;
    }

    emit(
      s.copyWith(
        isAutoGoalDraft: true,
        autoGoalDraftDirty: true,
        dailyGoalMlDraft: goalMlFromWeightKg(w),
        goalDraftDirty: false,
      ),
    );
  }

  void setDrinkPreset(int index, String raw) {
    final s = state;
    if (s is! PreferencesLoaded || index < 0 || index > 2) return;
    final parsed = int.tryParse(raw.trim());
    final next = List<int>.from(s.drinkPresetsDraft);
    next[index] = parsed ?? 0;
    emit(s.copyWith(drinkPresetsDraft: next, presetsDraftDirty: true));
  }

  void setReminderInterval(int? hours) {
    final s = state;
    if (s is! PreferencesLoaded) return;
    final h = (hours == null || hours <= 0) ? null : hours;
    final quietStart =
        h != null ? (s.quietHoursStartDraft ?? s.profile.quietHoursStart ?? '22:00') : s.quietHoursStartDraft;
    final quietEnd =
        h != null ? (s.quietHoursEndDraft ?? s.profile.quietHoursEnd ?? '08:00') : s.quietHoursEndDraft;
    emit(
      s.copyWith(
        reminderIntervalDraft: h,
        quietHoursStartDraft: quietStart,
        quietHoursEndDraft: quietEnd,
        reminderDraftDirty: true,
      ),
    );
  }

  void setQuietHoursStart(String value) {
    final s = state;
    if (s is! PreferencesLoaded) return;
    emit(s.copyWith(quietHoursStartDraft: value, reminderDraftDirty: true));
  }

  void setQuietHoursEnd(String value) {
    final s = state;
    if (s is! PreferencesLoaded) return;
    emit(s.copyWith(quietHoursEndDraft: value, reminderDraftDirty: true));
  }

  Future<void> save() async {
    final current = state;
    if (current is! PreferencesLoaded) return;
    if (_authService.currentUser == null) return;

    emit(current.copyWith(isSaving: true, errorMessage: null));
    try {
      final resolvedPresets = normalizeDrinkPresetsMl(current.drinkPresetsDraft);
      final off =
          current.reminderIntervalDraft == null || current.reminderIntervalDraft! <= 0;
      final start =
          current.quietHoursStartDraft ?? current.profile.quietHoursStart ?? '22:00';
      final end = current.quietHoursEndDraft ?? current.profile.quietHoursEnd ?? '08:00';

      final baseProfile = current.profile.copyWith(
        dailyGoalMl: current.dailyGoalMlDraft,
        isAutoGoalEnabled: current.isAutoGoalDraft,
        drinkPresets: resolvedPresets,
      );

      if (off) {
        await _firestoreService.updateUserProfile(
          dailyGoalMl: current.dailyGoalMlDraft,
          isAutoGoalEnabled: current.isAutoGoalDraft,
          drinkPresets: resolvedPresets,
          clearReminderIntervalHours: true,
          clearQuietHoursStart: true,
          clearQuietHoursEnd: true,
        );
        unawaited(_reminderScheduler.rescheduleReminders(lastIntakeAnchor: DateTime.now()));
        emit(
          current.copyWith(
            isSaving: false,
            goalDraftDirty: false,
            autoGoalDraftDirty: false,
            presetsDraftDirty: false,
            reminderDraftDirty: false,
            profile: baseProfile.copyWith(
              reminderIntervalHours: null,
              quietHoursStart: null,
              quietHoursEnd: null,
            ),
            errorMessage: null,
          ),
        );
      } else {
        await _firestoreService.updateUserProfile(
          dailyGoalMl: current.dailyGoalMlDraft,
          isAutoGoalEnabled: current.isAutoGoalDraft,
          drinkPresets: resolvedPresets,
          reminderIntervalHours: current.reminderIntervalDraft,
          quietHoursStart: start,
          quietHoursEnd: end,
        );
        unawaited(_reminderScheduler.rescheduleReminders(lastIntakeAnchor: DateTime.now()));
        emit(
          current.copyWith(
            isSaving: false,
            goalDraftDirty: false,
            autoGoalDraftDirty: false,
            presetsDraftDirty: false,
            reminderDraftDirty: false,
            profile: baseProfile.copyWith(
              reminderIntervalHours: current.reminderIntervalDraft,
              quietHoursStart: start,
              quietHoursEnd: end,
            ),
            errorMessage: null,
          ),
        );
      }
    } catch (e, st) {
      await recordCrashlyticsError(
        e,
        StackTrace.current,
        st,
        reason: 'PreferencesCubit.save',
      );
      emit(
        current.copyWith(
          isSaving: false,
          errorMessage: 'Could not save preferences. Try again.',
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _profileSub?.cancel();
    return super.close();
  }
}
