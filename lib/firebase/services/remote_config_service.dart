import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc_project_starter/common/utils/crashlytics.dart';

enum ProgressIndicatorType {
  circular,
  linear;

  static ProgressIndicatorType fromWire(String? value) {
    switch ((value ?? '').trim().toLowerCase()) {
      case 'linear':
        return ProgressIndicatorType.linear;
      case 'circular':
      default:
        return ProgressIndicatorType.circular;
    }
  }
}

class RemoteConfigService {
  RemoteConfigService({
    required FirebaseRemoteConfig remoteConfig,
  }) : _remoteConfig = remoteConfig;

  static const String progressIndicatorTypeKey = 'progress_indicator_type';
  static const ProgressIndicatorType fallbackProgressIndicatorType =
      ProgressIndicatorType.circular;

  final FirebaseRemoteConfig _remoteConfig;

  final StreamController<ProgressIndicatorType> _progressTypeController =
      StreamController<ProgressIndicatorType>.broadcast();

  Stream<ProgressIndicatorType> get progressIndicatorTypeStream =>
      _progressTypeController.stream;

  ProgressIndicatorType get progressIndicatorType {
    return ProgressIndicatorType.fromWire(
      _remoteConfig.getString(progressIndicatorTypeKey),
    );
  }

  Future<void> initialize() async {
    await _remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        // For training/dev UX we want RC changes to take effect immediately after publish.
        // If you later need stricter caching for prod, raise this value.
        minimumFetchInterval: Duration.zero,
      ),
    );

    // Application-side fallback when offline / fetch fails.
    await _remoteConfig.setDefaults(<String, Object>{
      progressIndicatorTypeKey: fallbackProgressIndicatorType.name,
    });

    // Load cached activated values (if any), then emit immediately.
    await _remoteConfig.ensureInitialized();
    _progressTypeController.add(progressIndicatorType);

    // Best-effort fetch; failures should not break app startup.
    await refresh();

    _remoteConfig.onConfigUpdated.listen((_) async {
      try {
        await _remoteConfig.activate();
      } finally {
        _progressTypeController.add(progressIndicatorType);
      }
    });
  }

  Future<void> refresh() async {
    try {
      await _remoteConfig.fetchAndActivate();
    } catch (e, st) {
      // Keep defaults/cached values; record for visibility.
      unawaited(
        recordCrashlyticsError(
          e,
          st,
          st,
          reason: 'RemoteConfigService: fetchAndActivate failed',
        ),
      );
    } finally {
      _progressTypeController.add(progressIndicatorType);
    }
  }

  @visibleForTesting
  Future<void> dispose() async {
    await _progressTypeController.close();
  }
}

