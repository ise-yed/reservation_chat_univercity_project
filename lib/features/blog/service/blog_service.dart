import 'package:dio/dio.dart';
import 'package:reservation_chat_univercity_project/core/utils/api_provider.dart';
import 'package:reservation_chat_univercity_project/core/utils/app_error.dart';
import 'package:reservation_chat_univercity_project/features/blog/service/model/blog_model.dart';

/// لایه سرویس مقالات و برچسب‌های بلاگ
class BlogServices {
  final Dio _dio;

  BlogServices({Dio? dio}) : _dio = dio ?? apiProvider;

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

  /// دریافت لیست صفحه‌بندی‌شده مقالات: GET /api/v1/blog/
  Future<BlogResponse> getBlogHomeData({
    required int page,
    required int limit,
    String? selectedTag,
    String? search,
  }) {
    final queryParams = <String, dynamic>{'page': page, 'page_size': limit};
    if (selectedTag != null && selectedTag.trim().isNotEmpty) {
      queryParams['tag'] = selectedTag.trim();
    }
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }

    return _request(() => _dio.get('blog/', queryParameters: queryParams), (
      data,
    ) {
      if (data is Map) {
        return BlogResponse.fromJson(
          Map<String, dynamic>.from(data),
          currentPage: page,
        );
      }
      throw AppException(
        AppErrorCode.unknown,
        serverMessage: 'Invalid blog list response',
      );
    });
  }

  /// دریافت لیست برچسب‌های موجود: GET /api/v1/blog/tags/
  Future<List<String>> getTagsList() {
    return _request(() => _dio.get('blog/tags/'), (data) {
      final rawList = (data is Map && data['tags'] is List)
          ? data['tags'] as List
          : (data is List ? data : const []);
      return rawList
          .map((e) => e.toString().trim())
          .where((t) => t.isNotEmpty)
          .toList();
    });
  }
}
