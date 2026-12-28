class NotificationModel {
  final List<NotificationDoc> results;
  final int count;
  final String? next;
  final String? previous;
  final int page;
  final int pageSize;

  const NotificationModel({
    required this.results,
    required this.count,
    this.next,
    this.previous,
    this.page = 1,
    this.pageSize = 20,
  });

  /// گترهای کمکی برای سازگاری عقب‌رو
  List<NotificationDoc> get docs => results;
  int get totalDocs => count;
  int get limit => pageSize;
  int get totalPages => (count / (pageSize > 0 ? pageSize : 20)).ceil();
  int get pagingCounter => ((page - 1) * pageSize) + 1;
  bool get hasPrevPage => previous != null || page > 1;
  bool get hasNextPage =>
      next != null || (page * (pageSize > 0 ? pageSize : 20) < count);
  int? get nextPage => hasNextPage ? page + 1 : null;
  int? get prevPage => page > 1 ? page - 1 : null;
  int get unseen => results.where((e) => !e.isRead).length;

  factory NotificationModel.fromJson(
    dynamic json, {
    int currentPage = 1,
    int limit = 20,
  }) {
    if (json is List) {
      final list = json
          .whereType()
          .map((e) => NotificationDoc.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return NotificationModel(
        results: list,
        count: list.length,
        page: currentPage,
        pageSize: limit,
      );
    }

    if (json is Map) {
      final map = Map<String, dynamic>.from(json);

      // ساختار استاندارد DRF Pagination
      if (map['results'] is List) {
        final list = (map['results'] as List)
            .whereType()
            .map((e) => NotificationDoc.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        return NotificationModel(
          results: list,
          count: (map['count'] as num?)?.toInt() ?? list.length,
          next: map['next']?.toString(),
          previous: map['previous']?.toString(),
          page: currentPage,
          pageSize: limit,
        );
      }

      // ساختار قدیمی‌تر (docs)
      if (map['docs'] is List) {
        final list = (map['docs'] as List)
            .whereType()
            .map((e) => NotificationDoc.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        return NotificationModel(
          results: list,
          count: (map['totalDocs'] as num?)?.toInt() ?? list.length,
          page: (map['page'] as num?)?.toInt() ?? currentPage,
          pageSize: (map['limit'] as num?)?.toInt() ?? limit,
          next: map['hasNextPage'] == true ? 'next' : null,
          previous: map['hasPrevPage'] == true ? 'prev' : null,
        );
      }
    }

    return NotificationModel(
      results: const [],
      count: 0,
      page: currentPage,
      pageSize: limit,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'results': results.map((e) => e.toJson()).toList(),
      'count': count,
      'next': next,
      'previous': previous,
      'page': page,
      'pageSize': pageSize,
    };
  }
}

/// مدل یک اعلان (Notification)
class NotificationDoc {
  final String id;
  final String type;
  final String typeDisplay;
  final String title;
  final String message;
  final bool isRead;
  final DateTime? readAt;
  final String? relatedObjectType;
  final String? relatedObjectId;
  final Map<String, dynamic>? data;
  final DateTime createdAt;

  const NotificationDoc({
    required this.id,
    required this.type,
    required this.typeDisplay,
    required this.title,
    required this.message,
    required this.isRead,
    this.readAt,
    this.relatedObjectType,
    this.relatedObjectId,
    this.data,
    required this.createdAt,
  });

  /// گترهای کمکی برای سازگاری عقب‌رو
  bool get seen => isRead;
  String get content => message;
  String get receiver => '';
  DateTime get updatedAt => readAt ?? createdAt;

  String get effectiveTitle =>
      typeDisplay.trim().isNotEmpty ? typeDisplay.trim() : title;

  NotificationDoc copyWith({
    String? id,
    String? type,
    String? typeDisplay,
    String? title,
    String? message,
    bool? isRead,
    DateTime? readAt,
    String? relatedObjectType,
    String? relatedObjectId,
    Map<String, dynamic>? data,
    DateTime? createdAt,
  }) {
    return NotificationDoc(
      id: id ?? this.id,
      type: type ?? this.type,
      typeDisplay: typeDisplay ?? this.typeDisplay,
      title: title ?? this.title,
      message: message ?? this.message,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      relatedObjectType: relatedObjectType ?? this.relatedObjectType,
      relatedObjectId: relatedObjectId ?? this.relatedObjectId,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory NotificationDoc.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic v) {
      if (v is DateTime) return v;
      if (v == null) return DateTime.now();
      return DateTime.tryParse(v.toString()) ?? DateTime.now();
    }

    return NotificationDoc(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      type: (json['type'] ?? 'default').toString(),
      typeDisplay: (json['type_display'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? json['content'] ?? '').toString(),
      isRead: json['is_read'] == true || json['seen'] == true,
      readAt: json['read_at'] != null ? parseDate(json['read_at']) : null,
      relatedObjectType: json['related_object_type']?.toString(),
      relatedObjectId: json['related_object_id']?.toString(),
      data: json['data'] is Map
          ? Map<String, dynamic>.from(json['data'] as Map)
          : null,
      createdAt: parseDate(json['created_at'] ?? json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'type_display': typeDisplay,
      'title': title,
      'message': message,
      'is_read': isRead,
      'read_at': readAt?.toIso8601String(),
      'related_object_type': relatedObjectType,
      'related_object_id': relatedObjectId,
      'data': data,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

/// مدل تنظیمات ثابت (نگهداری‌شده جهت سازگاری با app_setting.dart)
class AppConstSettingModel {
  final String? id;
  final String? laws;
  final String? vetCooperationLaws;
  final String? sellerCooperationLaws;
  final String? handoverLaws;
  final int? minVersion;
  final int? currentVersion;
  final String? createdAt;
  final String? updatedAt;
  final int? v;
  final List<String>? jobTitle;
  final List<String>? sendingGoodsType;
  final List<String>? shopHistory;
  final List<String>? shopType;

  const AppConstSettingModel({
    this.id,
    this.laws,
    this.vetCooperationLaws,
    this.sellerCooperationLaws,
    this.handoverLaws,
    this.minVersion,
    this.currentVersion,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.jobTitle,
    this.sendingGoodsType,
    this.shopHistory,
    this.shopType,
  });

  factory AppConstSettingModel.fromJson(Map<String, dynamic> json) {
    return AppConstSettingModel(
      id: json['_id']?.toString(),
      laws: json['laws']?.toString(),
      vetCooperationLaws: json['vetCooperationLaws']?.toString(),
      sellerCooperationLaws: json['sellerCooperationLaws']?.toString(),
      handoverLaws: json['handoverLaws']?.toString(),
      minVersion: (json['minVersion'] as num?)?.toInt(),
      currentVersion: (json['currentVersion'] as num?)?.toInt(),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
      v: (json['__v'] as num?)?.toInt(),
      jobTitle: (json['jobTitle'] as List?)?.map((e) => e.toString()).toList(),
      sendingGoodsType: (json['sendingGoodsType'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      shopHistory: (json['shopHistory'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      shopType: (json['shopType'] as List?)?.map((e) => e.toString()).toList(),
    );
  }
}
