part of 'auth_bloc.dart';

@immutable
sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// -------------------- Register --------------------
class RegisterLoading extends AuthState {
  const RegisterLoading();
}

class RegisterSuccess extends AuthState {
  final String message;

  const RegisterSuccess(this.message);
}

class RegisterError extends AuthState {
  final String message;
  final Map<String, dynamic>? fieldErrors;

  const RegisterError(this.message, {this.fieldErrors});
}

/// -------------------- Login --------------------
class LoginLoading extends AuthState {
  const LoginLoading();
}

class LoginSuccess extends AuthState {
  final UserModel user;

  const LoginSuccess(this.user);
}

class LoginError extends AuthState {
  final String message;
  final Map<String, dynamic>? fieldErrors;

  const LoginError(this.message, {this.fieldErrors});
}

/// -------------------- Logout --------------------
class LogoutLoading extends AuthState {
  const LogoutLoading();
}

class LogoutSuccess extends AuthState {
  const LogoutSuccess();
}

class LogoutError extends AuthState {
  final String message;

  const LogoutError(this.message);
}

/// -------------------- Forget Password Request --------------------
class ForgetPasswordRequestLoading extends AuthState {
  const ForgetPasswordRequestLoading();
}

class ForgetPasswordRequestSuccess extends AuthState {
  final String message;

  const ForgetPasswordRequestSuccess(this.message);
}

class ForgetPasswordRequestError extends AuthState {
  final String message;
  final Map<String, dynamic>? fieldErrors;

  const ForgetPasswordRequestError(this.message, {this.fieldErrors});
}

/// -------------------- Forget Password Verify --------------------
class ForgetPasswordVerifyLoading extends AuthState {
  const ForgetPasswordVerifyLoading();
}

class ForgetPasswordVerifySuccess extends AuthState {
  final String message;

  const ForgetPasswordVerifySuccess(this.message);
}

class ForgetPasswordVerifyError extends AuthState {
  final String message;
  final Map<String, dynamic>? fieldErrors;

  const ForgetPasswordVerifyError(this.message, {this.fieldErrors});
}

/// -------------------- Change Password Request --------------------
class ChangePasswordRequestLoading extends AuthState {
  const ChangePasswordRequestLoading();
}

class ChangePasswordRequestSuccess extends AuthState {
  final String message;

  const ChangePasswordRequestSuccess(this.message);
}

class ChangePasswordRequestError extends AuthState {
  final String message;
  final Map<String, dynamic>? fieldErrors;

  const ChangePasswordRequestError(this.message, {this.fieldErrors});
}

/// -------------------- Change Password --------------------
class ChangePasswordLoading extends AuthState {
  const ChangePasswordLoading();
}

class ChangePasswordSuccess extends AuthState {
  final String message;

  const ChangePasswordSuccess(this.message);
}

class ChangePasswordError extends AuthState {
  final String message;
  final Map<String, dynamic>? fieldErrors;

  const ChangePasswordError(this.message, {this.fieldErrors});
}
