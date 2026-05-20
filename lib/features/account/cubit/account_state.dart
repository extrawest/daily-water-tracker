import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

enum AccountFeedback { none, success, error }

class AccountState extends Equatable {
  const AccountState({
    this.isNotificationsEnabled = false,
    this.isNotificationPermissionBusy = true,
    this.isPhotoBusy = false,
    this.feedback = AccountFeedback.none,
    this.feedbackMessageKey,
  });

  final bool isNotificationsEnabled;
  final bool isNotificationPermissionBusy;
  final bool isPhotoBusy;
  final AccountFeedback feedback;
  final String? feedbackMessageKey;

  bool get hasFeedback =>
      feedback != AccountFeedback.none && feedbackMessageKey != null;

  String localizedFeedbackMessage() => feedbackMessageKey!.tr();

  AccountState copyWith({
    bool? isNotificationsEnabled,
    bool? isNotificationPermissionBusy,
    bool? isPhotoBusy,
    AccountFeedback? feedback,
    String? feedbackMessageKey,
    bool clearFeedback = false,
  }) {
    return AccountState(
      isNotificationsEnabled:
          isNotificationsEnabled ?? this.isNotificationsEnabled,
      isNotificationPermissionBusy:
          isNotificationPermissionBusy ?? this.isNotificationPermissionBusy,
      isPhotoBusy: isPhotoBusy ?? this.isPhotoBusy,
      feedback: clearFeedback ? AccountFeedback.none : (feedback ?? this.feedback),
      feedbackMessageKey:
          clearFeedback ? null : (feedbackMessageKey ?? this.feedbackMessageKey),
    );
  }

  @override
  List<Object?> get props => [
    isNotificationsEnabled,
    isNotificationPermissionBusy,
    isPhotoBusy,
    feedback,
    feedbackMessageKey,
  ];
}
