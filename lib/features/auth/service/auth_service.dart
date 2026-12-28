import 'package:dio/dio.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_constants.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';
import 'package:reservation_chat_univercity_project/core/utils/api_provider.dart';
import 'package:reservation_chat_univercity_project/core/utils/app_error.dart';
import 'package:reservation_chat_univercity_project/features/auth/service/models/user_model.dart';

/// لایه سرویس احراز هویت (ثبت‌نام، ورود، خروج، تمدید توکن و OTP تغییر/بازیابی رمز)
class AuthServices {
  final Dio _dio;

  AuthServices({Dio? dio}) : _dio = dio ?? apiProvider;

  Future<T> _request<T>(
    Future<Response<dynamic>> Function() call,
    T Function(dynamic data) parser,
  ) async {
    try {
      final response = await call();
      return parser(response.data);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw AppException(AppErrorCode.unknown, serverMessage: e.message);
    }
  }

  String _extractMessage(dynamic data, String fallback) {
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    return fallback;
  }

  /// ثبت‌نام کاربر جدید: POST /api/v1/auth/register/
  Future<String> register({
    required String email,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String password,
    required String passwordConfirm,
  }) {
    return _request(
      () => _dio.post(
        'auth/register/',
        data: {
          'email': email.trim(),
          'first_name': firstName.trim(),
          'last_name': lastName.trim(),
          'phone_number': phoneNumber.trim(),
          'password': password,
          'password_confirm': passwordConfirm,
        },
      ),
      (data) => _extractMessage(data, 'Registration successful'),
    );
  }

  /// ورود با ایمیل و رمز عبور: POST /api/v1/auth/login/
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final data = await _request<dynamic>(
      () => _dio.post(
        'auth/login/',
        data: {'email': email.trim(), 'password': password},
      ),
      (raw) => raw,
    );

    final tokens = data is Map ? data['tokens'] : null;
    final accessToken = tokens is Map ? tokens['access']?.toString() : null;
    final refreshToken = tokens is Map ? tokens['refresh']?.toString() : null;

    if (accessToken != null && accessToken.isNotEmpty) {
      await prefs.setString(AppConstants.userToken, accessToken);
    }
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await prefs.setString(AppConstants.userRefreshToken, refreshToken);
    }

    final userJson = data is Map ? data['user'] : null;
    if (userJson is Map) {
      return UserModel.fromJson(Map<String, dynamic>.from(userJson));
    }

    throw AppException(AppErrorCode.unknown, serverMessage: 'No access token');
  }

  /// خروج و ابطال Refresh Token: POST /api/v1/auth/logout/
  Future<void> logout() async {
    try {
      final refreshToken = prefs.getString(AppConstants.userRefreshToken);
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _dio.post('auth/logout/', data: {'refresh': refreshToken});
      }
    } catch (_) {
      // در صورت خطای شبکه/سرور نیز توکن‌های محلی باید پاک شوند
    } finally {
      await prefs.remove(AppConstants.userToken);
      await prefs.remove(AppConstants.userRefreshToken);
    }
  }

  /// تمدید بی‌صدای توکن هنگام شروع اپلیکیشن (بدون Interceptor برای جلوگیری از حلقه)
  Future<bool> refreshTokenOnStartup() async {
    final refreshToken = prefs.getString(AppConstants.userRefreshToken);
    if (refreshToken == null || refreshToken.isEmpty) {
      return false;
    }

    try {
      final plainDio = Dio(
        BaseOptions(
          baseUrl: AppConstants.appBaseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          validateStatus: (_) => true,
        ),
      );
      final response = await plainDio.post(
        'auth/refresh/',
        data: {'refresh': refreshToken},
        options: Options(contentType: 'application/json'),
      );

      if (response.statusCode == 200 && response.data is Map) {
        final newAccess = response.data['access']?.toString();
        final newRefresh = response.data['refresh']?.toString();
        if (newAccess != null && newAccess.isNotEmpty) {
          await prefs.setString(AppConstants.userToken, newAccess);
          if (newRefresh != null && newRefresh.isNotEmpty) {
            await prefs.setString(AppConstants.userRefreshToken, newRefresh);
          }
          return true;
        }
      }

      // تنها در صورت رد صریح توکن (400 / 401) اعتبار محلی پاک می‌شود
      if (response.statusCode == 400 || response.statusCode == 401) {
        await prefs.remove(AppConstants.userToken);
        await prefs.remove(AppConstants.userRefreshToken);
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// درخواست کد OTP فراموشی رمز: POST /api/v1/auth/password/reset/request-otp/
  Future<String> forgetPasswordRequest({required String email}) {
    return _request(
      () => _dio.post(
        'auth/password/reset/request-otp/',
        data: {'email': email.trim()},
      ),
      (data) => _extractMessage(data, 'OTP sent successfully'),
    );
  }

  /// تأیید OTP و تنظیم رمز جدید: POST /api/v1/auth/password/reset/confirm/
  Future<String> forgetPasswordVerify({
    required String email,
    required String code,
    required String newPassword,
    required String newPasswordConfirm,
  }) {
    return _request(
      () => _dio.post(
        'auth/password/reset/confirm/',
        data: {
          'email': email.trim(),
          'code': code.trim(),
          'new_password': newPassword,
          'new_password_confirm': newPasswordConfirm,
        },
      ),
      (data) => _extractMessage(data, 'Password reset successful'),
    );
  }

  /// درخواست کد OTP تغییر رمز (کاربر لاگین‌شده): POST /api/v1/auth/password/change/request-otp/
  Future<String> changePasswordRequest() {
    return _request(
      () => _dio.post('auth/password/change/request-otp/'),
      (data) => _extractMessage(data, 'OTP sent successfully'),
    );
  }

  /// تأیید تغییر رمز با رمز فعلی و کد OTP: POST /api/v1/auth/password/change/confirm/
  Future<String> changePassword({
    required String currentPassword,
    required String code,
    required String newPassword,
    required String newPasswordConfirm,
  }) {
    return _request(
      () => _dio.post(
        'auth/password/change/confirm/',
        data: {
          'current_password': currentPassword,
          'code': code.trim(),
          'new_password': newPassword,
          'new_password_confirm': newPasswordConfirm,
        },
      ),
      (data) => _extractMessage(data, 'Password changed successfully'),
    );
  }
}
