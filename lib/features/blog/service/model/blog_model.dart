import 'package:reservation_chat_univercity_project/core/constants/app_constants.dart';

class BlogResponse {
  final List<Blog> results;
  final int count;
  final int page;
  final int? nextPage;
  final int? prevPage;

  const BlogResponse({
    required this.results,
    required this.count,
    required this.page,
    this.nextPage,
    this.prevPage,
  });

  bool get hasNextPage => nextPage != null;
  bool get hasPrevPage => prevPage != null;

  factory BlogResponse.fromJson(
    Map<String, dynamic> json, {
    required int currentPage,
  }) {
    final rawList = (json['results'] ?? json['docs']) as List<dynamic>? ?? [];
    final nextVal = json['next'];
    final prevVal = json['previous'];

    int? parsedNextPage;
    if (nextVal is String && nextVal.isNotEmpty) {
      final uri = Uri.tryParse(nextVal);
      parsedNextPage =
          int.tryParse(uri?.queryParameters['page'] ?? '') ?? (currentPage + 1);
    } else if (json['nextPage'] is int) {
      parsedNextPage = json['nextPage'] as int;
    }

    int? parsedPrevPage;
    if (prevVal is String && prevVal.isNotEmpty) {
      final uri = Uri.tryParse(prevVal);
      parsedPrevPage =
          int.tryParse(uri?.queryParameters['page'] ?? '') ??
          (currentPage > 1 ? currentPage - 1 : null);
    } else if (json['prevPage'] is int) {
      parsedPrevPage = json['prevPage'] as int;
    }

    return BlogResponse(
      results: rawList
          .whereType<Map<String, dynamic>>()
          .map(Blog.fromJson)
          .toList(),
      count: (json['count'] ?? json['totalDocs'] ?? rawList.length) as int,
      page: currentPage,
      nextPage: parsedNextPage,
      prevPage: parsedPrevPage,
    );
  }
}

class BlogAuthor {
  final String id;
  final String fullName;
  final String email;

  const BlogAuthor({
    required this.id,
    required this.fullName,
    required this.email,
  });

  String get displayName =>
      fullName.trim().isNotEmpty ? fullName.trim() : email;

  factory BlogAuthor.fromJson(Map<String, dynamic> json) {
    return BlogAuthor(
      id: (json['id'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
    );
  }
}

class Blog {
  final String id;
  final String title;
  final String slug;
  final String summary;
  final String content;
  final String? image;
  final List<String> tags;
  final BlogAuthor? author;
  final bool isPublished;
  final int readingTimeMinutes;
  final String? publishedAt;
  final String? createdAt;
  final String? updatedAt;

  const Blog({
    required this.id,
    required this.title,
    required this.slug,
    required this.summary,
    required this.content,
    this.image,
    required this.tags,
    this.author,
    required this.isPublished,
    required this.readingTimeMinutes,
    this.publishedAt,
    this.createdAt,
    this.updatedAt,
  });

  String? get resolvedImageUrl {
    final raw = image?.trim();
    if (raw == null || raw.isEmpty) return null;
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    final baseUri = Uri.tryParse(AppConstants.appBaseUrl);
    if (baseUri == null || !baseUri.hasAuthority) return raw;
    final cleanPath = raw.startsWith('/') ? raw : '/$raw';
    return '${baseUri.origin}$cleanPath';
  }

  String? get effectiveDateIso => publishedAt ?? createdAt;

  factory Blog.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    final tagsList = rawTags is List
        ? rawTags
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList()
        : <String>[];

    final rawAuthor = json['author'];
    return Blog(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      summary: (json['summary'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      image: json['image']?.toString(),
      tags: tagsList,
      author: rawAuthor is Map<String, dynamic>
          ? BlogAuthor.fromJson(rawAuthor)
          : null,
      isPublished: json['is_published'] ?? true,
      readingTimeMinutes: (json['reading_time_minutes'] as num?)?.toInt() ?? 1,
      publishedAt: json['published_at']?.toString(),
      createdAt: (json['created_at'] ?? json['createdAt'])?.toString(),
      updatedAt: (json['updated_at'] ?? json['updatedAt'])?.toString(),
    );
  }
}
