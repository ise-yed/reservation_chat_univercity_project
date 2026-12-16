import 'package:dio/dio.dart';

import '../../../core/utils/api_provider.dart';
import '../../../core/utils/app_error.dart';
import '../models/support_ticket_model.dart';

class SupportService {
  static const _base = 'support/tickets';

  /// GET /api/v1/support/tickets/
  Future<SupportTicketPage> listTickets({int page = 1, String? status}) async {
    try {
      final params = <String, dynamic>{'page': page};
      if (status != null && status.isNotEmpty) params['status'] = status;
      final resp = await apiProvider.get('$_base/', queryParameters: params);
      return SupportTicketPage.fromJson(resp.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error as AppException;
      throw AppException(AppErrorCode.unknown, serverMessage: e.message);
    } catch (e) {
      throw AppException(AppErrorCode.unknown, serverMessage: e.toString());
    }
  }

  /// GET /api/v1/support/tickets/{id}/
  Future<SupportTicket> getTicket(String id) async {
    try {
      final resp = await apiProvider.get('$_base/$id/');
      return SupportTicket.fromJson(resp.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error as AppException;
      throw AppException(AppErrorCode.unknown, serverMessage: e.message);
    } catch (e) {
      throw AppException(AppErrorCode.unknown, serverMessage: e.toString());
    }
  }

  /// POST /api/v1/support/tickets/
  Future<SupportTicket> createTicket({
    required String subject,
    required String message,
  }) async {
    try {
      final resp = await apiProvider.post(
        '$_base/',
        data: {'subject': subject, 'message': message},
      );
      return SupportTicket.fromJson(resp.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error as AppException;
      throw AppException(AppErrorCode.unknown, serverMessage: e.message);
    } catch (e) {
      throw AppException(AppErrorCode.unknown, serverMessage: e.toString());
    }
  }

  /// POST /api/v1/support/tickets/{id}/messages/
  Future<SupportTicketMessage> sendReply({
    required String ticketId,
    required String body,
  }) async {
    try {
      final resp = await apiProvider.post(
        '$_base/$ticketId/messages/',
        data: {'body': body},
      );
      return SupportTicketMessage.fromJson(resp.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error as AppException;
      throw AppException(AppErrorCode.unknown, serverMessage: e.message);
    } catch (e) {
      throw AppException(AppErrorCode.unknown, serverMessage: e.toString());
    }
  }

  /// PATCH /api/v1/support/tickets/{id}/status/
  Future<void> closeTicket(String ticketId) async {
    try {
      await apiProvider.patch(
        '$_base/$ticketId/status/',
        data: {'status': 'closed'},
      );
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error as AppException;
      throw AppException(AppErrorCode.unknown, serverMessage: e.message);
    } catch (e) {
      throw AppException(AppErrorCode.unknown, serverMessage: e.toString());
    }
  }

  /// GET /api/v1/support/tickets/unread-count/
  Future<int> getUnreadCount() async {
    try {
      final resp = await apiProvider.get('$_base/unread-count/');
      return (resp.data['unread_count'] as num?)?.toInt() ?? 0;
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error as AppException;
      throw AppException(AppErrorCode.unknown, serverMessage: e.message);
    } catch (e) {
      throw AppException(AppErrorCode.unknown, serverMessage: e.toString());
    }
  }
}
