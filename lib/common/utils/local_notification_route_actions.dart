import 'dart:async';

import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/router.dart';
import 'package:flutter_bloc_project_starter/firebase/services/reminder_scheduler_service.dart';

Future<void> routeFromLocalNotificationTap(String? route) async {
  switch ((route ?? '').trim()) {
    case ReminderSchedulerService.hydrationReminderRoute:
      unawaited(
        InjectorModule.locator<ReminderSchedulerService>()
            .rescheduleReminders(),
      );
      goRouter.go(homeRoute);
      return;
    case 'account':
    case '':
      goRouter.go(accountRoute);
      return;
    default:
      goRouter.go(accountRoute);
  }
}
