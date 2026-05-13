import 'package:flutter_bloc_project_starter/common/constants/hydration_defaults.dart';
import 'package:flutter_bloc_project_starter/firebase/models/water_record_model.dart';

class HomeState {
  const HomeState({
    required this.records,
    required this.dailyLimitMl,
    required this.drinkPresetsMl,
    required this.isLoading,
    required this.errorCode,
    required this.selectedDate,
    required this.totalRawMl,
    required this.totalEffectiveMl,
  });

  final List<WaterRecordModel> records;
  final int dailyLimitMl;
  final List<int> drinkPresetsMl;
  final bool isLoading;
  final String? errorCode;

  final DateTime selectedDate;

  final int totalRawMl;

  final int totalEffectiveMl;

  HomeState copyWith({
    List<WaterRecordModel>? records,
    int? dailyLimitMl,
    List<int>? drinkPresetsMl,
    bool? isLoading,
    String? errorCode,
    DateTime? selectedDate,
    int? totalRawMl,
    int? totalEffectiveMl,
  }) {
    return HomeState(
      records: records ?? this.records,
      dailyLimitMl: dailyLimitMl ?? this.dailyLimitMl,
      drinkPresetsMl: drinkPresetsMl ?? this.drinkPresetsMl,
      isLoading: isLoading ?? this.isLoading,
      errorCode: errorCode ?? this.errorCode,
      selectedDate: selectedDate ?? this.selectedDate,
      totalRawMl: totalRawMl ?? this.totalRawMl,
      totalEffectiveMl: totalEffectiveMl ?? this.totalEffectiveMl,
    );
  }

  factory HomeState.initial() {
    final now = DateTime.now();
    return HomeState(
      records: const <WaterRecordModel>[],
      dailyLimitMl: 3000,
      drinkPresetsMl: List<int>.from(kDefaultDrinkPresetsMl),
      isLoading: true,
      errorCode: null,
      selectedDate: DateTime(now.year, now.month, now.day),
      totalRawMl: 0,
      totalEffectiveMl: 0,
    );
  }
}
