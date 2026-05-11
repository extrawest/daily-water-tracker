export 'package:flutter_bloc_project_starter/common/constants/hydration_defaults.dart';

/// Daily hydration goal slider & weight-based estimate (Step 1).
const int kDailyGoalMinMl = 500;
const int kDailyGoalMaxMl = 5000;
const int kDailyGoalStepMl = 50;
const int kMlPerKgEstimate = 35;

/// DEV-only: [DropdownButton] value for "Every 3 minutes (DEBUG)" (not persisted as hours).
const int kReminderDropdownDebugThreeMinutes = 99;

/// Stored in Firestore as [reminder_interval_minutes] when the debug interval is selected.
const int kDebugReminderIntervalMinutes = 3;
