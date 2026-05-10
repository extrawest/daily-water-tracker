import 'package:equatable/equatable.dart';
import 'package:flutter_bloc_project_starter/firebase/models/user_model.dart';

sealed class PreferencesState extends Equatable {
  const PreferencesState();

  @override
  List<Object?> get props => [];
}

class PreferencesLoading extends PreferencesState {
  const PreferencesLoading();
}

class PreferencesLoaded extends PreferencesState {
  const PreferencesLoaded({
    required this.profile,
    required this.dailyGoalMlDraft,
    required this.useWeightBasedGoal,
    required this.goalDraftDirty,
    required this.isSaving,
    this.errorMessage,
    this.snackMessage,
  });

  static const Object _noChange = Object();

  final UserModel profile;
  final int dailyGoalMlDraft;
  final bool useWeightBasedGoal;
  final bool goalDraftDirty;
  final bool isSaving;
  final String? errorMessage;

  /// One-shot info for [AppSnackBar] (e.g. weight missing); cleared after shown.
  final String? snackMessage;

  bool get hasDirtyGoal => goalDraftDirty || dailyGoalMlDraft != profile.dailyGoalMl;

  @override
  List<Object?> get props => [
        profile,
        dailyGoalMlDraft,
        useWeightBasedGoal,
        goalDraftDirty,
        isSaving,
        errorMessage,
        snackMessage,
      ];

  PreferencesLoaded copyWith({
    UserModel? profile,
    int? dailyGoalMlDraft,
    bool? useWeightBasedGoal,
    bool? goalDraftDirty,
    bool? isSaving,
    Object? errorMessage = _noChange,
    Object? snackMessage = _noChange,
  }) {
    return PreferencesLoaded(
      profile: profile ?? this.profile,
      dailyGoalMlDraft: dailyGoalMlDraft ?? this.dailyGoalMlDraft,
      useWeightBasedGoal: useWeightBasedGoal ?? this.useWeightBasedGoal,
      goalDraftDirty: goalDraftDirty ?? this.goalDraftDirty,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: identical(errorMessage, _noChange)
          ? this.errorMessage
          : errorMessage as String?,
      snackMessage: identical(snackMessage, _noChange)
          ? this.snackMessage
          : snackMessage as String?,
    );
  }
}
