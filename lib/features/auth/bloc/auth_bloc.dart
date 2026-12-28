import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:reservation_chat_univercity_project/core/utils/app_error.dart';
import 'package:reservation_chat_univercity_project/features/auth/service/auth_service.dart';
import 'package:reservation_chat_univercity_project/features/auth/service/models/user_model.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthServices authServices;

  AuthBloc([AuthServices? authServices])
    : authServices = authServices ?? AuthServices(),
      super(const AuthInitial()) {
    on<RegisterEvent>(_onRegister);
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
    on<ForgetPasswordRequestEvent>(_onForgetPasswordRequest);
    on<ForgetPasswordVerifyEvent>(_onForgetPasswordVerify);
    on<ChangePasswordRequestEvent>(_onChangePasswordRequest);
    on<ChangePasswordEvent>(_onChangePassword);
  }

  Future<void> _onRegister(RegisterEvent event, Emitter<AuthState> emit) async {
    emit(const RegisterLoading());
    try {
      final message = await authServices.register(
        email: event.email,
        firstName: event.firstName,
        lastName: event.lastName,
        phoneNumber: event.phoneNumber,
        password: event.password,
        passwordConfirm: event.passwordConfirm,
      );
      emit(RegisterSuccess(message));
    } catch (e) {
      emit(
        RegisterError(
          _errorMessage(e, includeFieldErrors: false),
          fieldErrors: _fieldErrors(e),
        ),
      );
    }
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(const LoginLoading());
    try {
      final user = await authServices.login(
        email: event.email,
        password: event.password,
      );
      emit(LoginSuccess(user));
    } catch (e) {
      emit(
        LoginError(
          _errorMessage(e, includeFieldErrors: false),
          fieldErrors: _fieldErrors(e),
        ),
      );
    }
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    emit(const LogoutLoading());
    try {
      await authServices.logout();
      emit(const LogoutSuccess());
    } catch (e) {
      emit(LogoutError(_errorMessage(e)));
    }
  }

  Future<void> _onForgetPasswordRequest(
    ForgetPasswordRequestEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const ForgetPasswordRequestLoading());
    try {
      final message = await authServices.forgetPasswordRequest(
        email: event.email,
      );
      emit(ForgetPasswordRequestSuccess(message));
    } catch (e) {
      emit(
        ForgetPasswordRequestError(
          _errorMessage(e, includeFieldErrors: false),
          fieldErrors: _fieldErrors(e),
        ),
      );
    }
  }

  Future<void> _onForgetPasswordVerify(
    ForgetPasswordVerifyEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const ForgetPasswordVerifyLoading());
    try {
      final message = await authServices.forgetPasswordVerify(
        email: event.email,
        code: event.code,
        newPassword: event.newPassword,
        newPasswordConfirm: event.newPasswordConfirm,
      );
      emit(ForgetPasswordVerifySuccess(message));
    } catch (e) {
      emit(
        ForgetPasswordVerifyError(
          _errorMessage(e, includeFieldErrors: false),
          fieldErrors: _fieldErrors(e),
        ),
      );
    }
  }

  Future<void> _onChangePasswordRequest(
    ChangePasswordRequestEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const ChangePasswordRequestLoading());
    try {
      final message = await authServices.changePasswordRequest();
      emit(ChangePasswordRequestSuccess(message));
    } catch (e) {
      emit(
        ChangePasswordRequestError(
          _errorMessage(e, includeFieldErrors: false),
          fieldErrors: _fieldErrors(e),
        ),
      );
    }
  }

  Future<void> _onChangePassword(
    ChangePasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const ChangePasswordLoading());
    try {
      final message = await authServices.changePassword(
        currentPassword: event.currentPassword,
        code: event.code,
        newPassword: event.newPassword,
        newPasswordConfirm: event.newPasswordConfirm,
      );
      emit(ChangePasswordSuccess(message));
    } catch (e) {
      emit(
        ChangePasswordError(
          _errorMessage(e, includeFieldErrors: false),
          fieldErrors: _fieldErrors(e),
        ),
      );
    }
  }

  Map<String, dynamic>? _fieldErrors(Object e) =>
      e is AppException ? e.errors : null;

  String _errorMessage(Object e, {bool includeFieldErrors = true}) =>
      getAppErrorMessage(e, includeFieldErrors: includeFieldErrors);
}
