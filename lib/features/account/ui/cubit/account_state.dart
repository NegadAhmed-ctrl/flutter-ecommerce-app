abstract class AccountState {}

class AccountInitial extends AccountState {}

class AccountLoading extends AccountState {}

class AccountSuccess extends AccountState {
  final String message;
  AccountSuccess(this.message);
}

class AccountError extends AccountState {
  final String message;
  AccountError(this.message);
}
