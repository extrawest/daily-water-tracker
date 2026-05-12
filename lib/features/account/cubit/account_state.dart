import 'package:equatable/equatable.dart';

sealed class AccountState extends Equatable {
  const AccountState();

  @override
  List<Object?> get props => [];
}

/// Main account UI state (photo row + notifications toggle).
final class AccountLoaded extends AccountState {
  const AccountLoaded({
    required this.isNotificationsEnabled,
    required this.isNotificationPermissionBusy,
    required this.isPhotoBusy,
  });

  /// ON only when Firestore preference is true **and** OS notification permission is granted.
  final bool isNotificationsEnabled;

  /// Checking OS permission or applying toggle / Firestore / scheduler.
  final bool isNotificationPermissionBusy;

  /// Profile photo upload/remove in progress.
  final bool isPhotoBusy;

  AccountLoaded copyWith({
    bool? isNotificationsEnabled,
    bool? isNotificationPermissionBusy,
    bool? isPhotoBusy,
  }) {
    return AccountLoaded(
      isNotificationsEnabled: isNotificationsEnabled ?? this.isNotificationsEnabled,
      isNotificationPermissionBusy:
          isNotificationPermissionBusy ?? this.isNotificationPermissionBusy,
      isPhotoBusy: isPhotoBusy ?? this.isPhotoBusy,
    );
  }

  @override
  List<Object?> get props => [
        isNotificationsEnabled,
        isNotificationPermissionBusy,
        isPhotoBusy,
      ];
}

final class AccountSuccess extends AccountState {
  const AccountSuccess(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class AccountError extends AccountState {
  const AccountError(this.error);

  final String error;

  @override
  List<Object?> get props => [error];
}
