import 'package:reservation_chat_univercity_project/core/constants/app_constants.dart';

enum ChatMessageType {
  text('text'),
  image('image'),
  document('document'),
  voice('voice');

  final String value;
  const ChatMessageType(this.value);

  static ChatMessageType fromValue(String? raw) {
    return switch (raw?.toLowerCase()) {
      'image' => ChatMessageType.image,
      'document' => ChatMessageType.document,
      'voice' => ChatMessageType.voice,
      _ => ChatMessageType.text,
    };
  }
}

enum MessageSendStatus { sending, sent, failed }

class ChatUserModel {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String fullName;
  final String phoneNumber;
  final bool isVerified;
  final String role;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ChatUserModel({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.phoneNumber,
    required this.isVerified,
    required this.role,
    this.createdAt,
    this.updatedAt,
  });

  bool get isProvider => role == 'provider';
  bool get isCustomer => role == 'customer';

  String get displayName {
    if (fullName.trim().isNotEmpty) return fullName.trim();
    final combined = '$firstName $lastName'.trim();
    if (combined.isNotEmpty) return combined;
    if (email.trim().isNotEmpty) return email.trim();
    return phoneNumber;
  }

  factory ChatUserModel.fromJson(Map<String, dynamic> json) {
    return ChatUserModel(
      id: (json['id'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      firstName: (json['first_name'] ?? '').toString(),
      lastName: (json['last_name'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      phoneNumber: (json['phone_number'] ?? '').toString(),
      isVerified: json['is_verified'] == true,
      role: (json['role'] ?? 'customer').toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'is_verified': isVerified,
      'role': role,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

class PaginatedMessagesResponse {
  final String? nextCursorUrl;
  final String? previousCursorUrl;
  final List<MessageModel> results;

  const PaginatedMessagesResponse({
    required this.results,
    this.nextCursorUrl,
    this.previousCursorUrl,
  });

  bool get hasMore => nextCursorUrl != null && nextCursorUrl!.isNotEmpty;

  factory PaginatedMessagesResponse.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    final items = rawResults is List
        ? rawResults
              .whereType()
              .map((e) => MessageModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : <MessageModel>[];

    return PaginatedMessagesResponse(
      nextCursorUrl: json['next']?.toString(),
      previousCursorUrl: json['previous']?.toString(),
      results: items,
    );
  }
}

class MessageModel {
  final String id;
  final String senderId;
  final ChatMessageType type;
  final String content;
  final String? attachment;
  final String? fileName;
  final int? fileSize;
  final String? mimeType;
  final bool isDeleted;
  final DateTime? deletedAt;
  final DateTime createdAt;

  // فیلدهای محلی کلاینت برای مدیریت Optimistic UI و تلاش مجدد
  final MessageSendStatus sendStatus;
  final String? localFilePath;

  const MessageModel({
    required this.id,
    required this.senderId,
    required this.type,
    required this.content,
    this.attachment,
    this.fileName,
    this.fileSize,
    this.mimeType,
    required this.isDeleted,
    this.deletedAt,
    required this.createdAt,
    this.sendStatus = MessageSendStatus.sent,
    this.localFilePath,
  });

  bool isMine(String currentUserId) => senderId == currentUserId;

  /// ساخت آدرس کامل فایل پیوست (پشتیبانی از آدرس نسبی WebSocket و آدرس کامل REST)
  String get resolvedAttachmentUrl {
    final raw = attachment?.trim() ?? '';
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    final baseUri = Uri.tryParse(AppConstants.appBaseUrl.trim());
    final origin = (baseUri != null && baseUri.hasAuthority)
        ? '${baseUri.scheme}://${baseUri.host}${baseUri.hasPort ? ':${baseUri.port}' : ''}'
        : '';
    final path = raw.startsWith('/') ? raw : '/$raw';
    return '$origin$path';
  }

  /// متن پیش‌نمایش برای نمایش در لیست مکالمات (Inbox)
  String get inboxPreviewText {
    if (isDeleted) {
      return 'این پیام توسط پزشک حذف شده است';
    }
    return switch (type) {
      ChatMessageType.text => content,
      ChatMessageType.image => '📷 تصویر',
      ChatMessageType.document =>
        '📎 ${fileName != null && fileName!.isNotEmpty ? fileName : 'فایل پیوست'}',
      ChatMessageType.voice => '🎤 پیام صوتی',
    };
  }

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    final parsedCreatedAt = json['created_at'] != null
        ? DateTime.tryParse(json['created_at'].toString())
        : null;

    return MessageModel(
      id: (json['id'] ?? '').toString(),
      senderId: (json['sender_id'] ?? '').toString(),
      type: ChatMessageType.fromValue(json['type']?.toString()),
      content: (json['content'] ?? '').toString(),
      attachment: json['attachment']?.toString(),
      fileName: json['file_name']?.toString(),
      fileSize: json['file_size'] is num
          ? (json['file_size'] as num).toInt()
          : int.tryParse(json['file_size']?.toString() ?? ''),
      mimeType: json['mime_type']?.toString(),
      isDeleted: json['is_deleted'] == true,
      deletedAt: json['deleted_at'] != null
          ? DateTime.tryParse(json['deleted_at'].toString())
          : null,
      createdAt: parsedCreatedAt ?? DateTime.now().toUtc(),
      sendStatus: MessageSendStatus.sent,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'type': type.value,
      'content': content,
      'attachment': attachment,
      'file_name': fileName,
      'file_size': fileSize,
      'mime_type': mimeType,
      'is_deleted': isDeleted,
      'deleted_at': deletedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  MessageModel copyWith({
    String? id,
    String? senderId,
    ChatMessageType? type,
    String? content,
    String? attachment,
    String? fileName,
    int? fileSize,
    String? mimeType,
    bool clearAttachment = false,
    bool? isDeleted,
    DateTime? deletedAt,
    DateTime? createdAt,
    MessageSendStatus? sendStatus,
    String? localFilePath,
  }) {
    return MessageModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      type: type ?? this.type,
      content: content ?? this.content,
      attachment: clearAttachment ? null : (attachment ?? this.attachment),
      fileName: clearAttachment ? null : (fileName ?? this.fileName),
      fileSize: clearAttachment ? null : (fileSize ?? this.fileSize),
      mimeType: clearAttachment ? null : (mimeType ?? this.mimeType),
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      sendStatus: sendStatus ?? this.sendStatus,
      localFilePath: clearAttachment
          ? null
          : (localFilePath ?? this.localFilePath),
    );
  }
}

class SendMessageRequest {
  final String conversationId;
  final ChatMessageType type;
  final String content;
  final String? filePath;
  final String? fileName;

  const SendMessageRequest({
    required this.conversationId,
    required this.type,
    this.content = '',
    this.filePath,
    this.fileName,
  });
}

class PaginatedConversationsResponse {
  final int count;
  final String? nextUrl;
  final String? previousUrl;
  final List<ConversationModel> results;

  const PaginatedConversationsResponse({
    required this.count,
    required this.results,
    this.nextUrl,
    this.previousUrl,
  });

  bool get hasMore => nextUrl != null && nextUrl!.isNotEmpty;

  factory PaginatedConversationsResponse.fromJson(dynamic json) {
    if (json is List) {
      final list = json
          .whereType()
          .map((e) => ConversationModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return PaginatedConversationsResponse(count: list.length, results: list);
    }

    if (json is Map) {
      final map = Map<String, dynamic>.from(json);
      final rawResults = map['results'];
      final items = rawResults is List
          ? rawResults
                .whereType()
                .map(
                  (e) =>
                      ConversationModel.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : <ConversationModel>[];

      return PaginatedConversationsResponse(
        count: (map['count'] as num?)?.toInt() ?? items.length,
        nextUrl: map['next']?.toString(),
        previousUrl: map['previous']?.toString(),
        results: items,
      );
    }

    return const PaginatedConversationsResponse(count: 0, results: []);
  }
}

class ConversationModel {
  final String id;
  final ChatUserModel customer;
  final ChatUserModel provider;
  final MessageModel? lastMessage;
  final String? patientLastReadMessageId;
  final String? doctorLastReadMessageId;
  final DateTime? patientLastReadAt;
  final DateTime? doctorLastReadAt;
  final int unreadCount;
  final bool? canSendMessage;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ConversationModel({
    required this.id,
    required this.customer,
    required this.provider,
    this.lastMessage,
    this.patientLastReadMessageId,
    this.doctorLastReadMessageId,
    this.patientLastReadAt,
    this.doctorLastReadAt,
    required this.unreadCount,
    this.canSendMessage,
    required this.createdAt,
    required this.updatedAt,
  });

  /// تشخیص کاربر مقابل (پزشک یا بیمار) بر اساس شناسه کاربر لاگین‌شده
  ChatUserModel getPeerUser(String myUserId) =>
      customer.id == myUserId ? provider : customer;

  /// بررسی اینکه آیا کاربر جاری در این مکالمه نقش پزشک را دارد یا خیر
  bool isCurrentUserProvider(String myUserId) => provider.id == myUserId;

  /// شناسه آخرین پیامی که طرف مقابل خوانده است (برای نمایش دو تیک روی پیام‌های من)
  String? getPeerLastReadMessageId(String myUserId) => customer.id == myUserId
      ? doctorLastReadMessageId
      : patientLastReadMessageId;

  /// زمان آخرین پیامی که طرف مقابل خوانده است
  DateTime? getPeerLastReadAt(String myUserId) =>
      customer.id == myUserId ? doctorLastReadAt : patientLastReadAt;

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: (json['id'] ?? '').toString(),
      customer: ChatUserModel.fromJson(
        json['customer'] is Map
            ? Map<String, dynamic>.from(json['customer'])
            : const {},
      ),
      provider: ChatUserModel.fromJson(
        json['provider'] is Map
            ? Map<String, dynamic>.from(json['provider'])
            : const {},
      ),
      lastMessage: json['last_message'] is Map
          ? MessageModel.fromJson(
              Map<String, dynamic>.from(json['last_message']),
            )
          : null,
      patientLastReadMessageId: json['patient_last_read_message']?.toString(),
      doctorLastReadMessageId: json['doctor_last_read_message']?.toString(),
      patientLastReadAt: json['patient_last_read_at'] != null
          ? DateTime.tryParse(json['patient_last_read_at'].toString())
          : null,
      doctorLastReadAt: json['doctor_last_read_at'] != null
          ? DateTime.tryParse(json['doctor_last_read_at'].toString())
          : null,
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      canSendMessage: json['can_send_message'] as bool?,
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now().toUtc(),
      updatedAt:
          DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }

  ConversationModel copyWith({
    String? id,
    ChatUserModel? customer,
    ChatUserModel? provider,
    MessageModel? lastMessage,
    String? patientLastReadMessageId,
    String? doctorLastReadMessageId,
    DateTime? patientLastReadAt,
    DateTime? doctorLastReadAt,
    int? unreadCount,
    bool? canSendMessage,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      customer: customer ?? this.customer,
      provider: provider ?? this.provider,
      lastMessage: lastMessage ?? this.lastMessage,
      patientLastReadMessageId:
          patientLastReadMessageId ?? this.patientLastReadMessageId,
      doctorLastReadMessageId:
          doctorLastReadMessageId ?? this.doctorLastReadMessageId,
      patientLastReadAt: patientLastReadAt ?? this.patientLastReadAt,
      doctorLastReadAt: doctorLastReadAt ?? this.doctorLastReadAt,
      unreadCount: unreadCount ?? this.unreadCount,
      canSendMessage: canSendMessage ?? this.canSendMessage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ChatAccessStatusModel {
  final String? conversationId;
  final bool canRead;
  final bool canSend;
  final String reason;
  final DateTime? serverNow;
  final DateTime? startsAt;
  final DateTime? endsAt;

  const ChatAccessStatusModel({
    this.conversationId,
    required this.canRead,
    required this.canSend,
    required this.reason,
    this.serverNow,
    this.startsAt,
    this.endsAt,
  });

  factory ChatAccessStatusModel.fromJson(Map<String, dynamic> json) {
    return ChatAccessStatusModel(
      conversationId: json['conversation_id']?.toString(),
      canRead: json['can_read'] == true,
      canSend: json['can_send'] == true,
      reason: (json['reason'] ?? '').toString(),
      serverNow: json['server_now'] != null
          ? DateTime.tryParse(json['server_now'].toString())
          : null,
      startsAt: json['starts_at'] != null
          ? DateTime.tryParse(json['starts_at'].toString())
          : null,
      endsAt: json['ends_at'] != null
          ? DateTime.tryParse(json['ends_at'].toString())
          : null,
    );
  }
}
