import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/utils/crashlytics.dart';
import 'package:flutter_bloc_project_starter/features/preferences/preferences_constants.dart';
import 'package:flutter_bloc_project_starter/firebase/models/user_model.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';

import 'preferences_state.dart';

class PreferencesCubit extends Cubit<PreferencesState> {
  PreferencesCubit({
    required AuthService authService,
    required FirestoreService firestoreService,
  })  : _authService = authService,
        _firestoreService = firestoreService,
        super(const PreferencesLoading());

  final AuthService _authService;
  final FirestoreService _firestoreService;

  StreamSubscription<UserModel?>? _profileSub;

  Future<void> initialize() async {
    await _profileSub?.cancel();
    _profileSub = _firestoreService.watchUserProfile().listen((profile) {
      if (_authService.currentUser == null || profile == null) return;

      final prev = state;
      if (prev is PreferencesLoaded) {
        var draft = prev.dailyGoalMlDraft;
        var useW = prev.useWeightBasedGoal;
        var dirty = prev.goalDraftDirty;

        if (useW) {
          final w = profile.weightKg;
          if (w != null && w > 0) {
            draft = _goalFromWeightKg(w);
          } else {
            useW = false;
            dirty = true;
          }
        } else if (!dirty && !prev.isSaving) {
          draft = profile.dailyGoalMl;
        }

        emit(
          prev.copyWith(
            profile: profile,
            dailyGoalMlDraft: draft,
            useWeightBasedGoal: useW,
            goalDraftDirty: dirty,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          PreferencesLoaded(
            profile: profile,
            dailyGoalMlDraft: profile.dailyGoalMl,
            useWeightBasedGoal: false,
            goalDraftDirty: false,
            isSaving: false,
          ),
        );
      }
    });
  }

  void clearSnackMessage() {
    final s = state;
    if (s is PreferencesLoaded && s.snackMessage != null) {
      emit(s.copyWith(snackMessage: null));
    }
  }

  void setDailyGoalMl(int rawMl) {
    final s = state;
    if (s is! PreferencesLoaded || s.useWeightBasedGoal) return;
    emit(
      s.copyWith(
        dailyGoalMlDraft: _snapDailyGoalMl(rawMl),
        goalDraftDirty: true,
      ),
    );
  }

  void setUseWeightBased(bool enabled) {
    final s = state;
    if (s is! PreferencesLoaded) return;

    if (!enabled) {
      emit(s.copyWith(useWeightBasedGoal: false));
      return;
    }

    final w = s.profile.weightKg;
    if (w == null || w <= 0) {
      emit(
        s.copyWith(
          useWeightBasedGoal: false,
          snackMessage: 'Please set your weight in My Profile first.',
        ),
      );
      return;
    }

    emit(
      s.copyWith(
        useWeightBasedGoal: true,
        dailyGoalMlDraft: _goalFromWeightKg(w),
        goalDraftDirty: true,
      ),
    );
  }

  Future<void> save() async {
    final current = state;
    if (current is! PreferencesLoaded) return;
    if (_authService.currentUser == null) return;

    emit(current.copyWith(isSaving: true, errorMessage: null));
    try {
      await _firestoreService.updateUserProfile(
        dailyGoalMl: current.dailyGoalMlDraft,
      );
      emit(
        current.copyWith(
          isSaving: false,
          goalDraftDirty: false,
          profile: current.profile.copyWith(dailyGoalMl: current.dailyGoalMlDraft),
          errorMessage: null,
        ),
      );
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

  static int _snapDailyGoalMl(int raw) {
    var v = raw.clamp(kDailyGoalMinMl, kDailyGoalMaxMl);
    final offset = v - kDailyGoalMinMl;
    v = kDailyGoalMinMl + (offset / kDailyGoalStepMl).round() * kDailyGoalStepMl;
    return v.clamp(kDailyGoalMinMl, kDailyGoalMaxMl);
  }

  static int _goalFromWeightKg(int kg) => _snapDailyGoalMl(kg * kMlPerKgEstimate);

  @override
  Future<void> close() async {
    await _profileSub?.cancel();
    return super.close();
  }
}
