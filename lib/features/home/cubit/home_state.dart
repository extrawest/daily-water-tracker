import 'package:flutter_bloc_project_starter/firebase/models/water_record_model.dart';

class HomeState {
  const HomeState({
    required this.records,
    required this.dailyLimitMl,
    required this.isLoading,
  });

  final List<WaterRecordModel> records;
  final int dailyLimitMl;
  final bool isLoading;

  int get totalMl => records.fold<int>(0, (sum, r) => sum + r.milliliters);

  HomeState copyWith({
    List<WaterRecordModel>? records,
    int? dailyLimitMl,
    bool? isLoading,
  }) {
    return HomeState(
      records: records ?? this.records,
      dailyLimitMl: dailyLimitMl ?? this.dailyLimitMl,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  factory HomeState.initial() => const HomeState(records: <WaterRecordModel>[], dailyLimitMl: 3000, isLoading: true);
}

