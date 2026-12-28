import 'package:dio/dio.dart';
import 'package:reservation_chat_univercity_project/core/utils/api_provider.dart';
import 'package:reservation_chat_univercity_project/core/utils/app_error.dart';
import 'package:reservation_chat_univercity_project/features/messaging/service/models/chat_models.dart';

/// لایه سرویس REST چت پزشکی (Inbox، تاریخچه پیام‌ها، ارسال/حذف پیام، Read Pointer و دسترسی نوبت)
class ChatServices {
  final Dio _dio;

  ChatServices({Dio? dio}) : _dio = dio ?? apiProvider;

  Future<T> _request<T>(
    Future<Response<dynamic>> Function() call,
    T Function(Response<dynamic> response) parser, {
    String? forbiddenMessage,
  }) async {
    try {
      final response = await call();
      return parser(response);
    } on DioException catch (e) {
      if (forbiddenMessage != null && e.response?.statusCode == 403) {
        throw AppException(
          AppErrorCode.forbidden,
          serverMessage: forbiddenMessage,
        );
      }
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      throw AppException(AppErrorCode.unknown, serverMessage: e.message);
    }
  }

  /// دریافت لیست مکالمات (Inbox): GET /api/v1/chat/conversations/
  Future<PaginatedConversationsResponse> getConversations({int page = 1}) {
    return _request(
      () => _dio.get('chat/conversations/', queryParameters: {'page': page}),
      (res) => PaginatedConversationsResponse.fromJson(res.data),
    );
  }

  /// دریافت جزئیات یک مکالمه و نشانگرهای خوانده‌شدن:
  /// GET /api/v1/chat/conversations/{conversation_id}/
  Future<ConversationModel> getConversationDetail({
    required String conversationId,
  }) {
    return _request(() => _dio.get('chat/conversations/$conversationId/'), (
      res,
    ) {
      if (res.data is Map) {
        return ConversationModel.fromJson(
          Map<String, dynamic>.from(res.data as Map),
        );
      }
      throw AppException(
        AppErrorCode.unknown,
        serverMessage: 'Invalid conversation detail response',
      );
    });
  }

  /// دریافت تاریخچه پیام‌ها با Cursor Pagination:
  /// GET /api/v1/chat/conversations/{conversation_id}/messages/?cursor=...
  Future<PaginatedMessagesResponse> getConversationMessages({
    required String conversationId,
    String? cursorUrl,
  }) {
    String? cursorToken;
    if (cursorUrl != null && cursorUrl.isNotEmpty) {
      final uri = Uri.tryParse(cursorUrl);
      cursorToken = uri?.queryParameters['cursor'] ?? cursorUrl;
    }

    return _request(
      () => _dio.get(
        'chat/conversations/$conversationId/messages/',
        queryParameters: {
          if (cursorToken != null && cursorToken.isNotEmpty)
            'cursor': cursorToken,
        },
      ),
      (res) {
        if (res.data is Map) {
          return PaginatedMessagesResponse.fromJson(
            Map<String, dynamic>.from(res.data as Map),
          );
        }
        throw AppException(
          AppErrorCode.unknown,
          serverMessage: 'Invalid message history response',
        );
      },
    );
  }

  /// ارسال پیام متنی (JSON) یا فایل/تصویر/ویس (Multipart):
  /// POST /api/v1/chat/conversations/{conversation_id}/messages/
  Future<MessageModel> sendMessage({
    required SendMessageRequest request,
  }) async {
    final endpoint = 'chat/conversations/${request.conversationId}/messages/';
    final Object payload;

    if (request.type == ChatMessageType.text) {
      payload = {'type': request.type.value, 'content': request.content.trim()};
    } else {
      if (request.filePath == null || request.filePath!.isEmpty) {
        throw AppException(
          AppErrorCode.unknown,
          serverMessage: 'فایل پیوست انتخاب نشده است.',
        );
      }

      final multipartFile = await MultipartFile.fromFile(
        request.filePath!,
        filename: request.fileName,
      );

      payload = FormData.fromMap({
        'type': request.type.value,
        if (request.content.trim().isNotEmpty)
          'content': request.content.trim(),
        'attachment': multipartFile,
      });
    }

    return _request(
      () => _dio.post(endpoint, data: payload),
      (res) {
        if (res.data is Map) {
          return MessageModel.fromJson(
            Map<String, dynamic>.from(res.data as Map),
          );
        }
        throw AppException(
          AppErrorCode.unknown,
          serverMessage: 'Invalid send message response',
        );
      },
      forbiddenMessage:
          'زمان ویزیت آنلاین شما فعال نیست یا مجوز ارسال پیام ندارید.',
    );
  }

  /// حذف نرم پیام (فقط توسط پزشک): DELETE /api/v1/chat/messages/{message_id}/
  Future<void> deleteMessage({required String messageId}) {
    return _request(() => _dio.delete('chat/messages/$messageId/'), (_) {});
  }

  /// آپدیت نشانگر آخرین پیام خوانده‌شده از طریق REST:
  /// POST /api/v1/chat/conversations/{conversation_id}/read/
  Future<bool> updateReadPointer({
    required String conversationId,
    required String lastReadMessageId,
  }) {
    return _request(
      () => _dio.post(
        'chat/conversations/$conversationId/read/',
        data: {'last_read_message_id': lastReadMessageId},
      ),
      (res) => res.statusCode == 200,
    );
  }

  /// بررسی وضعیت دسترسی چت برای یک نوبت مشخص:
  /// GET /api/v1/appointments/{appointment_id}/chat-access/
  Future<ChatAccessStatusModel> getAppointmentChatAccess({
    required String appointmentId,
  }) {
    return _request(
      () => _dio.get('appointments/$appointmentId/chat-access/'),
      (res) {
        if (res.data is Map) {
          return ChatAccessStatusModel.fromJson(
            Map<String, dynamic>.from(res.data as Map),
          );
        }
        throw AppException(
          AppErrorCode.unknown,
          serverMessage: 'Invalid chat access response',
        );
      },
    );
  }

  /// خاتمه و تکمیل دستی ویزیت آنلاین توسط پزشک:
  /// POST /api/v1/appointments/{appointment_id}/complete/
  Future<void> completeAppointmentVisit({required String appointmentId}) {
    return _request(
      () => _dio.post('appointments/$appointmentId/complete/'),
      (_) {},
    );
  }
}
