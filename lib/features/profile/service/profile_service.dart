import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:reservation_chat_univercity_project/core/constants/app_setting.dart';
import 'package:reservation_chat_univercity_project/core/utils/api_provider.dart';
import 'package:reservation_chat_univercity_project/core/utils/app_error.dart';
import 'package:reservation_chat_univercity_project/features/auth/service/models/user_model.dart';
import 'package:reservation_chat_univercity_project/features/profile/service/model/profile_models.dart';

/// لایه سرویس حساب کاربری، ثبت توکن FCM و مدیریت اعلان‌ها
class ProfileService {
  final Dio _dio;

  ProfileService({Dio? dio}) : _dio = dio ?? apiProvider;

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

  /// ویرایش مشخصات کاربر جاری: PATCH /api/v1/auth/me/
  Future<UserModel> editProfile({required UserModel user}) {
    return _request(
      () => _dio.patch('auth/me/', data: user.toJson()),
      (data) => UserModel.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }

  /// دریافت اطلاعات کاربر جاری: GET /api/v1/auth/me/
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _dio.get('auth/me/');
      return UserModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (e) {
      if (e.error is AppException) {
        final appEx = e.error as AppException;
        if (appEx.code == AppErrorCode.unauthorized) {
          final uid = currentUserModel.id;
          await prefs.clear();
          isLogin.value = false;
          currentUserModel = UserModel();
          if (uid != null && uid.isNotEmpty) {
            debugPrint('User $uid logged out due to unauthorized access.');
          }
        }
        throw appEx;
      }
      throw AppException(AppErrorCode.unknown, serverMessage: e.message);
    }
  }

  /// ثبت توکن دستگاه در FCM: POST /api/v1/notifications/devices/register/
  Future<void> updateFirebaseToken({
    required String? firebaseToken,
    String? deviceType,
  }) {
    return _request(
      () => _dio.post(
        'notifications/devices/register/',
        data: {
          'registration_id': firebaseToken,
          if (deviceType != null) 'device_type': deviceType,
        },
      ),
      (_) {},
    );
  }

  /// دریافت لیست صفحه‌بندی‌شده اعلان‌ها: GET /api/v1/notifications/
  Future<NotificationModel> getNotificationData({int? page, int? limit}) {
    final p = page ?? 1;
    final l = limit ?? 20;
    return _request(
      () => _dio.get(
        'notifications/',
        queryParameters: {'page': p, 'page_size': l},
      ),
      (data) => NotificationModel.fromJson(data, currentPage: p, limit: l),
    );
  }

  /// دریافت جزئیات یک اعلان: GET /api/v1/notifications/<id>/
  Future<NotificationDoc> getNotificationDetail(String id) {
    return _request(
      () => _dio.get('notifications/$id/'),
      (data) =>
          NotificationDoc.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }

  /// علامت‌گذاری یک اعلان به عنوان خوانده‌شده: POST /api/v1/notifications/<id>/mark-read/
  Future<NotificationDoc> markNotificationAsRead(String id) {
    return _request(
      () => _dio.post('notifications/$id/mark-read/'),
      (data) =>
          NotificationDoc.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }

  /// علامت‌گذاری تمام اعلان‌ها به عنوان خوانده‌شده: POST /api/v1/notifications/mark-all-read/
  Future<int> markAllNotificationsAsRead() {
    return _request(
      () => _dio.post('notifications/mark-all-read/'),
      (data) =>
          data is Map ? ((data['marked_as_read'] as num?)?.toInt() ?? 0) : 0,
    );
  }

  Future<int> seenNotification() => markAllNotificationsAsRead();
}
