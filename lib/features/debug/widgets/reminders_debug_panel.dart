import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/services/app_bootstrapper.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_primary_button.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_snackbar.dart';
import 'package:flutter_bloc_project_starter/features/preferences/reminder_messages.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';
import 'package:flutter_bloc_project_starter/firebase/models/user_model.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/local_notifications_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/reminder_scheduler_service.dart';
import 'package:intl/intl.dart';

class RemindersDebugPanel extends StatefulWidget {
  const RemindersDebugPanel({super.key});

  @override
  State<RemindersDebugPanel> createState() => _RemindersDebugPanelState();
}

class _RemindersDebugPanelState extends State<RemindersDebugPanel> {
  final ReminderSchedulerService _scheduler =
      InjectorModule.locator<ReminderSchedulerService>();
  final LocalNotificationsService _local =
      InjectorModule.locator<LocalNotificationsService>();
  final FirestoreService _firestore =
      InjectorModule.locator<FirestoreService>();
  final AuthService _auth = InjectorModule.locator<AuthService>();

  static final _dateFmt = DateFormat('yyyy-MM-dd HH:mm:ss');

  UserModel? _profile;
  bool _busy = false;
  DateTime? _lastProfileFetch;
  Timer? _uiTimer;
  Timer? _syncTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_initialLoad()),
    );
    _uiTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _syncTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      unawaited(_pullNextSlot(silent: true));
    });
  }

  @override
  void dispose() {
    _uiTimer?.cancel();
    _syncTimer?.cancel();
    super.dispose();
  }

  Future<void> _initialLoad() async {
    setState(() => _busy = true);
    try {
      await _pullNextSlot(silent: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pullNextSlot({required bool silent}) async {
    if (!mounted) return;
    if (!silent) setState(() => _busy = true);
    try {
      await ReminderSchedulerService.ensureTimeZonesInitialized();
      await _scheduler.syncDebugNextSlotIfStale();
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        _profile = null;
      } else {
        final now = DateTime.now();
        if (_profile == null ||
            _lastProfileFetch == null ||
            now.difference(_lastProfileFetch!) > const Duration(seconds: 45)) {
          _profile = await _firestore.getUserProfile();
          _lastProfileFetch = now;
        }
      }
      if (mounted) setState(() {});
    } finally {
      if (!silent && mounted) setState(() => _busy = false);
    }
  }

  bool get _remindersEnabled {
    final p = _profile;
    if (p == null) return false;
    if (flutterFlavor.isDev && (p.reminderIntervalMinutes ?? 0) > 0)
      return true;
    return (p.reminderIntervalHours ?? 0) > 0;
  }

  String? _countdownToNext() {
    final next = _scheduler.debugNextScheduledReminderLocal;
    if (next == null) return null;
    final d = next.difference(DateTime.now());
    if (d.isNegative) return 'Updating…';
    final m = d.inMinutes;
    final s = d.inSeconds.remainder(60);
    return 'in ${m}m ${s.toString().padLeft(2, '0')}s';
  }

  Future<void> _resetScheduler() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _scheduler.rescheduleReminders(lastIntakeAnchor: DateTime.now());
      final uid = _auth.currentUser?.uid;
      if (uid != null) {
        _profile = await _firestore.getUserProfile();
        _lastProfileFetch = DateTime.now();
      }
      if (mounted) setState(() {});
      if (mounted) {
        AppSnackBar.showSuccess(
          context,
          title: 'Reminders',
          message: 'Schedule refreshed from now.',
          dismissAfter: const Duration(seconds: 3),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _testInstantLocalPush() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ReminderSchedulerService.ensureTimeZonesInitialized();
      await _local.ensureAndroidSchedulingPermissions();
      await _local.requestIosNotificationPermissions();

      final copy = ReminderMessages.pick();
      await _local.showDebugImmediateNotification(
        id: LocalNotificationsService.debugScheduledTestNotificationId,
        title: copy.title,
        body: copy.body,
        routePayload: ReminderSchedulerService.hydrationReminderRoute,
      );
      if (mounted) {
        AppSnackBar.showSuccess(
          context,
          title: 'Test push',
          message: 'Sent.',
          dismissAfter: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      if (mounted) AppSnackBar.showError(context, 'Test push failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = _scheduler.debugNextScheduledReminderLocal;
    final nextLabel = next == null ? 'None' : _dateFmt.format(next);
    final countdown = _countdownToNext();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 4, right: 10),
                decoration: BoxDecoration(
                  color: _remindersEnabled
                      ? const Color(0xFF1B9A59)
                      : const Color(0xFFE44125),
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Next Reminder',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.55,
                        ),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      nextLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (countdown != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        countdown,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.6,
                          ),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AppGradientButton(
            label: 'Reset & reschedule',
            icon: Icons.restore_rounded,
            busy: _busy,
            enabled: !_busy,
            onTap: () => unawaited(_resetScheduler()),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _busy ? null : () => unawaited(_testInstantLocalPush()),
            icon: const Icon(Icons.notifications_active_outlined, size: 20),
            label: const Text('Test push now (instant)'),
            style: OutlinedButton.styleFrom(
              foregroundColor: brandBlue,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
              side: BorderSide(color: brandBlue.withValues(alpha: 0.45)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
