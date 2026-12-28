part of 'auth_bloc.dart';

@immutable
sealed class AuthEvent {
  const AuthEvent();
}

/// -------------------- Register --------------------
class RegisterEvent extends AuthEvent {
  final String email;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String password;
  final String passwordConfirm;

  const RegisterEvent({
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.password,
    required this.passwordConfirm,
  });
}

/// -------------------- Login --------------------
class LoginEvent extends AuthEvent {
  final String email;
  final String password;

  const LoginEvent({required this.email, required this.password});
}

/// -------------------- Logout --------------------
class LogoutEvent extends AuthEvent {
  const LogoutEvent();
}

/// -------------------- Forget Password Request --------------------
class ForgetPasswordRequestEvent extends AuthEvent {
  final String email;

  const ForgetPasswordRequestEvent({required this.email});
}

/// -------------------- Forget Password Verify --------------------
class ForgetPasswordVerifyEvent extends AuthEvent {
  final String email;
  final String code;
  final String newPassword;
  final String newPasswordConfirm;

  const ForgetPasswordVerifyEvent({
    required this.email,
    required this.code,
    required this.newPassword,
    required this.newPasswordConfirm,
  });
}

/// -------------------- Change Password Request --------------------
class ChangePasswordRequestEvent extends AuthEvent {
  const ChangePasswordRequestEvent();
}

/// -------------------- Change Password --------------------
class ChangePasswordEvent extends AuthEvent {
  final String currentPassword;
  final String code;
  final String newPassword;
  final String newPasswordConfirm;

  const ChangePasswordEvent({
    required this.currentPassword,
    required this.code,
    required this.newPassword,
    required this.newPasswordConfirm,
  });
}
