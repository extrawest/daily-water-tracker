import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc_project_starter/common/utils/crashlytics.dart';
import 'package:flutter_bloc_project_starter/features/preferences/reminder_messages.dart';
import 'package:flutter_bloc_project_starter/features/preferences/services/reminder_quiet_hours.dart';
import 'package:flutter_bloc_project_starter/firebase/models/user_model.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/local_notifications_service.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Local scheduled reminders from Firestore preferences (interval + quiet hours).
/// Resets anchor after each drink log; tap on notification reschedules the chain.
class ReminderSchedulerService {
  ReminderSchedulerService({
    required AuthService authService,
    required FirestoreService firestoreService,
    required LocalNotificationsService localNotifications,
  })  : _auth = authService,
        _firestore = firestoreService,
        _local = localNotifications;

  final AuthService _auth;
  final FirestoreService _firestore;
  final LocalNotificationsService _local;

  static const String hydrationReminderRoute = 'hydration_reminder';

  static const int _scheduleStartId = 910001;
  static const int _scheduleEndId = 910024;
  static const int _futureSlotCount = 24;

  static bool _timeZonesReady = false;

  /// Call once before any [tz.TZDateTime.from(..., tz.local)] scheduling.
  static Future<void> ensureTimeZonesInitialized() async {
    if (_timeZonesReady) return;
    try {
      tzdata.initializeTimeZones();
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
      _timeZonesReady = true;
    } catch (e, st) {
      await basicRecordCrashlyticsError(e, st, reason: 'ReminderSchedulerService.ensureTimeZonesInitialized');
      try {
        tzdata.initializeTimeZones();
        tz.setLocalLocation(tz.UTC);
        _timeZonesReady = true;
      } catch (_) {}
    }
  }

  /// Clears all local hydration reminder slots.
  Future<void> cancelAllScheduled() async {
    await _local.cancelNotificationIdsInclusive(_scheduleStartId, _scheduleEndId);
  }

  /// Reads profile + [lastIntakeAnchor]; if reminders off or signed out, cancels.
  /// Otherwise schedules [_futureSlotCount] one-shot notifications from the anchor.
  Future<void> rescheduleReminders({DateTime? lastIntakeAnchor}) async {
    await ensureTimeZonesInitialized();
    if (!_timeZonesReady) return;

    final user = _auth.currentUser;
    if (user == null) {
      await cancelAllScheduled();
      return;
    }

    UserModel? profile;
    try {
      profile = await _firestore.getUserProfile();
    } catch (e, st) {
      await recordCrashlyticsError(e, StackTrace.current, st, reason: 'ReminderSchedulerService.getUserProfile');
      return;
    }
    if (profile == null) {
      await cancelAllScheduled();
      return;
    }

    final interval = profile.reminderIntervalHours;
    if (interval == null || interval <= 0) {
      await cancelAllScheduled();
      return;
    }

    await cancelAllScheduled();

    await _local.requestIosNotificationPermissions();
    await _local.requestAndroidExactAlarmPermission();

    final anchor = lastIntakeAnchor ?? DateTime.now();
    final qs = ReminderQuietHours.parseMinutes(profile.quietHoursStart);
    final qe = ReminderQuietHours.parseMinutes(profile.quietHoursEnd);

    final now = DateTime.now();
    var slot = 0;
    var k = 0;
    const maxK = 200;
    DateTime? prevAccepted;

    while (slot < _futureSlotCount && k < maxK) {
      k++;
      final raw = anchor.add(Duration(hours: interval * k));
      final adjusted = ReminderQuietHours.adjustIfInQuiet(
        raw,
        quietStartMin: qs,
        quietEndMin: qe,
      );
      if (!adjusted.isAfter(now.add(const Duration(seconds: 2)))) {
        continue;
      }
      if (prevAccepted != null && !adjusted.isAfter(prevAccepted)) {
        continue;
      }
      prevAccepted = adjusted;

      final copy = ReminderMessages.pick();
      final id = _scheduleStartId + slot;
      slot++;

      try {
        await _local.scheduleZonedOneShot(
          id: id,
          when: adjusted,
          title: copy.title,
          body: copy.body,
          routePayload: hydrationReminderRoute,
        );
      } catch (e, st) {
        await recordCrashlyticsError(e, StackTrace.current, st, reason: 'ReminderSchedulerService.schedule slot');
        if (kDebugMode) {
          // ignore: avoid_print
          print('ReminderSchedulerService: failed to schedule id=$id at $adjusted: $e');
        }
      }
    }
  }
}
