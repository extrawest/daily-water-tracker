import 'package:equatable/equatable.dart';

abstract class AccountState extends Equatable {
  const AccountState();

  @override
  List<Object?> get props => [];
}

class AccountInitial extends AccountState {
  const AccountInitial();
}

class AccountLoading extends AccountState {
  const AccountLoading();
}

class AccountSuccess extends AccountState {
  final String message;

  const AccountSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class AccountError extends AccountState {
  final String error;

  const AccountError(this.error);

  @override
  List<Object?> get props => [error];
}
