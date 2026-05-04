import 'dart:developer' as developer;

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/widgets.dart';

/// Central place for Firebase Analytics: custom events + [navigatorObserver] for screen views.
///
/// Events are best-effort (failures are swallowed) so analytics never breaks user flows.
/// DebugView: enable platform debug mode, then Firebase Console → Analytics → DebugView.
class AnalyticsService {
  AnalyticsService({FirebaseAnalytics? analytics})
      : _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;

  /// Single observer for [GoRouter] / [Navigator] — do not register twice.
  static final FirebaseAnalyticsObserver navigatorObserver =
      FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance);

  Future<void> _safe(String label, Future<void> Function() fn) async {
    try {
      await fn();
    } catch (e, st) {
      developer.log('Analytics skipped: $label', error: e, stackTrace: st);
    }
  }

  /// Task: [drink_water] when user adds a drink; [value] = ml (GA4-style numeric value).
  Future<void> logDrinkWater({
    required int volumeMl,
    required String drinkTypeWire,
  }) {
    return _safe('drink_water', () async {
      await _analytics.logEvent(
        name: 'drink_water',
        parameters: <String, Object>{
          'volume_ml': volumeMl,
          'value': volumeMl.toDouble(),
          'drink_type': drinkTypeWire,
        },
      );
    });
  }

  /// When an existing day entry is saved after edit.
  Future<void> logWaterRecordUpdated({
    required int volumeMl,
    required String drinkTypeWire,
  }) {
    return _safe('water_record_updated', () async {
      await _analytics.logEvent(
        name: 'water_record_updated',
        parameters: <String, Object>{
          'volume_ml': volumeMl,
          'drink_type': drinkTypeWire,
        },
      );
    });
  }

  /// When a day entry is removed.
  Future<void> logWaterRecordDeleted() {
    return _safe('water_record_deleted', () async {
      await _analytics.logEvent(name: 'water_record_deleted');
    });
  }

  /// Task: profile photo changed (upload, URL set, or cleared).
  Future<void> logPhotoUpdated() {
    return _safe('photo_updated', () async {
      await _analytics.logEvent(name: 'photo_updated');
    });
  }

  /// Task: display name changed in Firestore profile.
  Future<void> logNameUpdated() {
    return _safe('name_updated', () async {
      await _analytics.logEvent(name: 'name_updated');
    });
  }
}
