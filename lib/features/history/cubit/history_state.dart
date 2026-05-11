import 'package:equatable/equatable.dart';
import 'package:flutter_bloc_project_starter/firebase/models/hydration_log_entry.dart';

/// One calendar day block in the hydration log (newest days first in the full list).
class HistoryDaySection extends Equatable {
  const HistoryDaySection({
    required this.calendarDay,
    required this.entries,
  });

  final DateTime calendarDay;

  /// Rows for this day, newest sip first.
  final List<HydrationLogEntry> entries;

  double get totalEffectiveMl =>
      entries.fold(0.0, (sum, e) => sum + e.record.effectiveHydrationMl);

  @override
  List<Object?> get props => [calendarDay, entries];
}

sealed class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object?> get props => [];
}

class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

class HistoryEmpty extends HistoryState {
  const HistoryEmpty({required this.dailyGoalMl});

  final int dailyGoalMl;

  @override
  List<Object?> get props => [dailyGoalMl];
}

class HistoryReady extends HistoryState {
  const HistoryReady({
    required this.sections,
    required this.dailyGoalMl,
  });

  final List<HistoryDaySection> sections;
  final int dailyGoalMl;

  @override
  List<Object?> get props => [sections, dailyGoalMl];
}

class HistoryError extends HistoryState {
  const HistoryError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
