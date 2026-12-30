import 'package:dio/dio.dart';
import 'package:reservation_chat_univercity_project/core/utils/api_provider.dart';
import 'package:reservation_chat_univercity_project/core/utils/app_error.dart';
import 'package:reservation_chat_univercity_project/features/appointments/service/model/appointment_models.dart';
import 'package:reservation_chat_univercity_project/features/home/services/model/home_models.dart';

/// لایه سرویس نوبت‌دهی، رزرو اسلات و مدیریت پرداخت‌های آنلاین و حضوری
class AppointmentServices {
  final Dio _dio;

  AppointmentServices({Dio? dio}) : _dio = dio ?? apiProvider;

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

  /// دریافت جزئیات پروفایل یک پزشک: GET /api/v1/providers/<provider_id>/
  Future<ProviderProfileModel> getProviderDetail(String providerId) {
    return _request(() => _dio.get('providers/$providerId/'), (data) {
      if (data is Map<String, dynamic>) {
        return ProviderProfileModel.fromJson(Map<String, dynamic>.from(data));
      }
      throw AppException(AppErrorCode.unknown, serverMessage: 'پزشک یافت نشد');
    });
  }

  /// دریافت لیست پروفایل‌های پزشکی کاربر جاری: GET /api/v1/providers/my/
  Future<List<ProviderProfileModel>> getMyProviderProfiles() {
    return _request(
      () => _dio.get('providers/my/'),
      (data) =>
          PaginatedProvidersResponse.fromJson(data, currentPage: 1).results,
    );
  }

  /// دریافت لیست خدمات فعال پزشک: GET /api/v1/offerings/providers/<provider_id>/
  Future<List<OfferingModel>> getProviderOfferings(String providerId) {
    return _request(() => _dio.get('offerings/providers/$providerId/'), (data) {
      List<dynamic> rawList = const [];
      if (data is Map<String, dynamic> && data['results'] is List) {
        rawList = data['results'] as List;
      } else if (data is List) {
        rawList = data;
      }
      return rawList
          .map((x) => OfferingModel.fromJson(Map<String, dynamic>.from(x)))
          .where((o) => o.isActive)
          .toList();
    });
  }

  /// دریافت ساعت‌های آزاد پزشک در تاریخ مشخص:
  /// GET /api/v1/availability/slots/?provider_id=X&offering_id=Y&date=YYYY-MM-DD
  Future<AvailableSlotsResponse> getAvailableSlots({
    required String providerId,
    required String offeringId,
    required String date,
  }) {
    return _request(
      () => _dio.get(
        'availability/slots/',
        queryParameters: {
          'provider_id': providerId,
          'offering_id': offeringId,
          'date': date,
        },
      ),
      (data) {
        if (data is Map<String, dynamic>) {
          return AvailableSlotsResponse.fromJson(
            Map<String, dynamic>.from(data),
          );
        }
        throw AppException(
          AppErrorCode.unknown,
          serverMessage: 'خطا در دریافت ساعت‌های خالی',
        );
      },
    );
  }

  /// ثبت نوبت جدید: POST /api/v1/appointments/
  Future<AppointmentModel> createAppointment({
    required String providerId,
    required String offeringId,
    required String startAt,
    required String paymentMethod,
    String notes = '',
  }) {
    return _request(
      () => _dio.post(
        'appointments/',
        data: {
          'provider_id': providerId,
          'offering_id': offeringId,
          'start_at': startAt,
          'payment_method': paymentMethod,
          'notes': notes,
        },
      ),
      (data) {
        if (data is Map<String, dynamic>) {
          return AppointmentModel.fromJson(Map<String, dynamic>.from(data));
        }
        throw AppException(
          AppErrorCode.unknown,
          serverMessage: 'خطا در ثبت نوبت',
        );
      },
    );
  }

  /// دریافت نوبت‌های بیمار جاری: GET /api/v1/appointments/my/
  Future<PaginatedAppointmentsResponse> getMyAppointments({
    int page = 1,
    int pageSize = 50,
    String? status,
  }) {
    return _request(
      () => _dio.get(
        'appointments/my/',
        queryParameters: {
          'page': page,
          'page_size': pageSize,
          if (status != null && status.isNotEmpty) 'status': status,
        },
      ),
      (data) => PaginatedAppointmentsResponse.fromJson(data, currentPage: page),
    );
  }

  /// دریافت نوبت‌های یک پزشک: GET /api/v1/appointments/providers/<provider_id>/
  Future<PaginatedAppointmentsResponse> getProviderAppointments({
    required String providerId,
    int page = 1,
    int pageSize = 50,
    String? status,
  }) {
    return _request(
      () => _dio.get(
        'appointments/providers/$providerId/',
        queryParameters: {
          'page': page,
          'page_size': pageSize,
          if (status != null && status.isNotEmpty) 'status': status,
        },
      ),
      (data) => PaginatedAppointmentsResponse.fromJson(data, currentPage: page),
    );
  }

  /// لغو نوبت: POST /api/v1/appointments/<pk>/cancel/
  Future<AppointmentModel> cancelAppointment({
    required String appointmentId,
    String cancelReason = '',
  }) {
    return _request(
      () => _dio.post(
        'appointments/$appointmentId/cancel/',
        data: {'cancel_reason': cancelReason},
      ),
      (data) => AppointmentModel.fromJson(Map<String, dynamic>.from(data)),
    );
  }

  /// تغییر وضعیت نوبت توسط پزشک: PATCH /api/v1/appointments/<pk>/status/
  Future<AppointmentModel> updateAppointmentStatus({
    required String appointmentId,
    required String status,
  }) {
    return _request(
      () => _dio.patch(
        'appointments/$appointmentId/status/',
        data: {'status': status},
      ),
      (data) => AppointmentModel.fromJson(Map<String, dynamic>.from(data)),
    );
  }

  /// خاتمه و تکمیل دستی ویزیت آنلاین توسط پزشک:
  /// POST /api/v1/appointments/<appointment_id>/complete/
  Future<void> completeOnlineVisit({required String appointmentId}) {
    return _request(
      () => _dio.post('appointments/$appointmentId/complete/'),
      (_) {},
    );
  }

  /// شروع یا تلاش مجدد پرداخت آنلاین: POST /api/v1/payments/<pk>/pay/
  Future<PaymentModel> startOnlinePayment({required String paymentId}) {
    return _request(
      () => _dio.post('payments/$paymentId/pay/'),
      (data) => PaymentModel.fromJson(Map<String, dynamic>.from(data)),
    );
  }

  /// فراخوانی مستقیم لینک بازگشت درگاه آزمایشی (MockGateway)
  Future<Map<String, dynamic>> verifyGatewayCallbackUrl({
    required String payUrl,
    bool simulateFailure = false,
  }) {
    final targetUrl = simulateFailure
        ? payUrl.replaceAll('status=OK', 'status=NOK')
        : payUrl;
    return _request(
      () => _dio.getUri(Uri.parse(targetUrl)),
      (data) =>
          data is Map ? Map<String, dynamic>.from(data) : {'status': 'paid'},
    );
  }

  /// تایید پرداخت حضوری در مطب توسط پزشک: POST /api/v1/payments/<pk>/mark-paid/
  Future<PaymentModel> markPaidInPerson({required String paymentId}) {
    return _request(
      () => _dio.post('payments/$paymentId/mark-paid/'),
      (data) => PaymentModel.fromJson(Map<String, dynamic>.from(data)),
    );
  }

  Future<PaymentModel> getPaymentDetail({required String paymentId}) async {
    try {
      final response = await apiProvider.get('payments/$paymentId/');
      return PaymentModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error as AppException;
      throw AppException(AppErrorCode.unknown, serverMessage: e.message);
    }
  }
}
