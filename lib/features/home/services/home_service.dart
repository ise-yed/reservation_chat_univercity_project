import 'package:dio/dio.dart';
import 'package:reservation_chat_univercity_project/core/utils/api_provider.dart';
import 'package:reservation_chat_univercity_project/core/utils/app_error.dart';
import 'package:reservation_chat_univercity_project/features/home/services/model/home_models.dart';

/// لایه سرویس صفحه خانه (دریافت تخصص‌ها و لیست صفحه‌بندی‌شده پزشکان)
class HomeServices {
  final Dio _dio;

  HomeServices({Dio? dio}) : _dio = dio ?? apiProvider;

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

  /// دریافت لیست تخصص‌های فعال: GET /api/v1/categories/
  Future<List<CategoryModel>> getCategories() {
    return _request(() => _dio.get('categories/'), (data) {
      final rawList = (data is Map && data['results'] is List)
          ? data['results'] as List
          : (data is List ? data : const []);
      return rawList
          .whereType()
          .map((x) => CategoryModel.fromJson(Map<String, dynamic>.from(x)))
          .toList();
    });
  }

  /// دریافت لیست صفحه‌بندی‌شده پزشکان: GET /api/v1/providers/
  Future<PaginatedProvidersResponse> getProviders({
    required int page,
    int pageSize = 10,
    String? specialtyId,
    String? search,
  }) {
    final queryParams = <String, dynamic>{
      'page': page,
      'page_size': pageSize,
      if (specialtyId != null && specialtyId.trim().isNotEmpty)
        'specialty_id': specialtyId.trim(),
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };

    return _request(
      () => _dio.get('providers/', queryParameters: queryParams),
      (data) => PaginatedProvidersResponse.fromJson(data, currentPage: page),
    );
  }
}
