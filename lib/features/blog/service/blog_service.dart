import 'package:dio/dio.dart';
import 'package:reservation_chat_univercity_project/core/utils/api_provider.dart';
import 'package:reservation_chat_univercity_project/core/utils/app_error.dart';
import 'package:reservation_chat_univercity_project/features/blog/service/model/blog_model.dart';

class BlogServices {
  Future<BlogResponse> getBlogHomeData({
    required int page,
    required int limit,
    String? selectedTag,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{'page': page, 'page_size': limit};
      if (selectedTag != null && selectedTag.trim().isNotEmpty) {
        queryParams['tag'] = selectedTag.trim();
      }
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }

      final response = await apiProvider.get(
        'blog/',
        queryParameters: queryParams,
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        return BlogResponse.fromJson(data, currentPage: page);
      }
      throw AppException(
        AppErrorCode.unknown,
        serverMessage: 'Invalid blog list response',
      );
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error as AppException;
      throw AppException(AppErrorCode.unknown, serverMessage: e.message);
    }
  }

  Future<List<String>> getTagsList() async {
    try {
      final response = await apiProvider.get('blog/tags/');
      final data = response.data;
      if (data is Map<String, dynamic> && data['tags'] is List) {
        return (data['tags'] as List).map((e) => e.toString()).toList();
      }
      if (data is List) {
        return data.map((e) => e.toString()).toList();
      }
      return const [];
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error as AppException;
      throw AppException(AppErrorCode.unknown, serverMessage: e.message);
    }
  }
}
