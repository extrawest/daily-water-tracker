import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

sealed class AccountState extends Equatable {
  const AccountState();

  @override
  List<Object?> get props => [];
}

final class AccountLoaded extends AccountState {
  const AccountLoaded({
    required this.isNotificationsEnabled,
    required this.isNotificationPermissionBusy,
    required this.isPhotoBusy,
  });

  final bool isNotificationsEnabled;

  final bool isNotificationPermissionBusy;

  final bool isPhotoBusy;

  AccountLoaded copyWith({
    bool? isNotificationsEnabled,
    bool? isNotificationPermissionBusy,
    bool? isPhotoBusy,
  }) {
    return AccountLoaded(
      isNotificationsEnabled:
          isNotificationsEnabled ?? this.isNotificationsEnabled,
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
  const AccountSuccess(this.messageKey);

  final String messageKey;

  String localizedMessage() => messageKey.tr();

  @override
  List<Object?> get props => [messageKey];
}

final class AccountError extends AccountState {
  const AccountError(this.messageKey);

  final String messageKey;

  String localizedMessage() => messageKey.tr();

  @override
  List<Object?> get props => [messageKey];
}
