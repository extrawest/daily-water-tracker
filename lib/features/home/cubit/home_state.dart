import 'package:flutter_bloc_project_starter/firebase/models/water_record_model.dart';

class HomeState {
  const HomeState({
    required this.records,
    required this.dailyLimitMl,
    required this.isLoading,
    required this.errorCode,
  });

  final List<WaterRecordModel> records;
  final int dailyLimitMl;
  final bool isLoading;
  final String? errorCode;

  int get totalMl => records.fold<int>(0, (sum, r) => sum + r.milliliters);

  HomeState copyWith({
    List<WaterRecordModel>? records,
    int? dailyLimitMl,
    bool? isLoading,
    String? errorCode,
  }) {
    return HomeState(
      records: records ?? this.records,
      dailyLimitMl: dailyLimitMl ?? this.dailyLimitMl,
      isLoading: isLoading ?? this.isLoading,
      errorCode: errorCode ?? this.errorCode,
    );
  }

  factory HomeState.initial() => const HomeState(
    records: <WaterRecordModel>[],
    dailyLimitMl: 3000,
    isLoading: true,
    errorCode: null,
  );
}
