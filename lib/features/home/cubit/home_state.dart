import 'package:flutter_bloc_project_starter/firebase/models/water_record_model.dart';

class HomeState {
  const HomeState({
    required this.records,
    required this.dailyLimitMl,
    required this.isLoading,
    required this.errorCode,
    required this.selectedDate,
  });

  final List<WaterRecordModel> records;
  final int dailyLimitMl;
  final bool isLoading;
  final String? errorCode;

  /// Calendar day (local) the user is viewing; time fields should be ignored.
  final DateTime selectedDate;

  /// Σ(volume × coefficient), rounded — drives the circular progress vs [dailyLimitMl].
  int get totalEffectiveMl => records
      .fold<double>(0, (sum, r) => sum + r.effectiveHydrationMl)
      .round();

  /// Physical volume Σ ml (for future “overall volume” / stats screens).
  int get totalRawMl => records.fold<int>(0, (sum, r) => sum + r.volumeMl);

  HomeState copyWith({
    List<WaterRecordModel>? records,
    int? dailyLimitMl,
    bool? isLoading,
    String? errorCode,
    DateTime? selectedDate,
  }) {
    return HomeState(
      records: records ?? this.records,
      dailyLimitMl: dailyLimitMl ?? this.dailyLimitMl,
      isLoading: isLoading ?? this.isLoading,
      errorCode: errorCode ?? this.errorCode,
      selectedDate: selectedDate ?? this.selectedDate,
    );
  }

  factory HomeState.initial() {
    final now = DateTime.now();
    return HomeState(
      records: const <WaterRecordModel>[],
      dailyLimitMl: 3000,
      isLoading: true,
      errorCode: null,
      selectedDate: DateTime(now.year, now.month, now.day),
    );
  }
}
