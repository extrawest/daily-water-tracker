import 'package:flutter_bloc_project_starter/firebase/models/water_record_model.dart';
import 'package:flutter_bloc_project_starter/firebase/services/remote_config_service.dart';

class HomeState {
  const HomeState({
    required this.records,
    required this.dailyLimitMl,
    required this.isLoading,
    required this.errorCode,
    required this.selectedDate,
    required this.totalRawMl,
    required this.totalEffectiveMl,
    required this.progressIndicatorType,
  });

  final List<WaterRecordModel> records;
  final int dailyLimitMl;
  final bool isLoading;
  final String? errorCode;

  /// Calendar day (local) the user is viewing; time fields should be ignored.
  final DateTime selectedDate;

  /// Σ physical volume (ml), no coefficient.
  final int totalRawMl;

  /// Σ(volume × coefficient), rounded — progress ring vs [dailyLimitMl].
  final int totalEffectiveMl;

  final ProgressIndicatorType progressIndicatorType;

  HomeState copyWith({
    List<WaterRecordModel>? records,
    int? dailyLimitMl,
    bool? isLoading,
    String? errorCode,
    DateTime? selectedDate,
    int? totalRawMl,
    int? totalEffectiveMl,
    ProgressIndicatorType? progressIndicatorType,
  }) {
    return HomeState(
      records: records ?? this.records,
      dailyLimitMl: dailyLimitMl ?? this.dailyLimitMl,
      isLoading: isLoading ?? this.isLoading,
      errorCode: errorCode ?? this.errorCode,
      selectedDate: selectedDate ?? this.selectedDate,
      totalRawMl: totalRawMl ?? this.totalRawMl,
      totalEffectiveMl: totalEffectiveMl ?? this.totalEffectiveMl,
      progressIndicatorType:
          progressIndicatorType ?? this.progressIndicatorType,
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
      totalRawMl: 0,
      totalEffectiveMl: 0,
      progressIndicatorType:
          RemoteConfigService.fallbackProgressIndicatorType,
    );
  }
}
