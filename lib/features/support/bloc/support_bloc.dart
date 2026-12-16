import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/app_error.dart';
import '../models/support_ticket_model.dart';
import '../service/support_service.dart';

part 'support_event.dart';
part 'support_state.dart';

class SupportBloc extends Bloc<SupportEvent, SupportState> {
  final SupportService _service;

  SupportBloc(this._service) : super(SupportInitial()) {
    on<LoadTicketsEvent>(_onLoadTickets);
    on<RefreshTicketsEvent>(_onRefreshTickets);
    on<CreateTicketEvent>(_onCreateTicket);
    on<LoadTicketDetailEvent>(_onLoadTicketDetail);
    on<RefreshTicketDetailEvent>(_onRefreshTicketDetail);
    on<SendReplyEvent>(_onSendReply);
    on<CloseTicketEvent>(_onCloseTicket);
    on<LoadUnreadCountEvent>(_onLoadUnreadCount);
  }

  Future<void> _onLoadTickets(
    LoadTicketsEvent event,
    Emitter<SupportState> emit,
  ) async {
    emit(TicketsLoadingState());
    try {
      final page = await _service.listTickets(page: 1, status: event.statusFilter);
      emit(TicketsLoadedState(page: page, currentPage: 1));
    } catch (e) {
      emit(TicketsErrorState(_msg(e)));
    }
  }

  Future<void> _onRefreshTickets(
    RefreshTicketsEvent event,
    Emitter<SupportState> emit,
  ) async {
    // Silent refresh — no loading spinner
    try {
      final page = await _service.listTickets(page: 1, status: event.statusFilter);
      emit(TicketsLoadedState(page: page, currentPage: 1, silent: true));
    } catch (_) {
      // Don't disrupt UI for background poll errors
    }
  }

  Future<void> _onCreateTicket(
    CreateTicketEvent event,
    Emitter<SupportState> emit,
  ) async {
    emit(CreateTicketLoadingState());
    try {
      final ticket = await _service.createTicket(
        subject: event.subject,
        message: event.message,
      );
      emit(CreateTicketSuccessState(ticket));
    } catch (e) {
      emit(CreateTicketErrorState(_msg(e)));
    }
  }

  Future<void> _onLoadTicketDetail(
    LoadTicketDetailEvent event,
    Emitter<SupportState> emit,
  ) async {
    emit(TicketDetailLoadingState());
    try {
      final ticket = await _service.getTicket(event.ticketId);
      emit(TicketDetailLoadedState(ticket));
    } catch (e) {
      emit(TicketDetailErrorState(_msg(e)));
    }
  }

  Future<void> _onRefreshTicketDetail(
    RefreshTicketDetailEvent event,
    Emitter<SupportState> emit,
  ) async {
    // Silent refresh for polling
    try {
      final ticket = await _service.getTicket(event.ticketId);
      emit(TicketDetailLoadedState(ticket, silent: true));
    } catch (_) {}
  }

  Future<void> _onSendReply(
    SendReplyEvent event,
    Emitter<SupportState> emit,
  ) async {
    emit(SendReplyLoadingState());
    try {
      await _service.sendReply(ticketId: event.ticketId, body: event.body);
      // Reload full detail to get updated status and messages
      final ticket = await _service.getTicket(event.ticketId);
      emit(SendReplySuccessState());
      emit(TicketDetailLoadedState(ticket));
    } catch (e) {
      emit(SendReplyErrorState(_msg(e)));
    }
  }

  Future<void> _onCloseTicket(
    CloseTicketEvent event,
    Emitter<SupportState> emit,
  ) async {
    emit(CloseTicketLoadingState());
    try {
      await _service.closeTicket(event.ticketId);
      final ticket = await _service.getTicket(event.ticketId);
      emit(CloseTicketSuccessState());
      emit(TicketDetailLoadedState(ticket));
    } catch (e) {
      emit(CloseTicketErrorState(_msg(e)));
    }
  }

  Future<void> _onLoadUnreadCount(
    LoadUnreadCountEvent event,
    Emitter<SupportState> emit,
  ) async {
    try {
      final count = await _service.getUnreadCount();
      emit(UnreadCountLoadedState(count));
    } catch (_) {}
  }

  String _msg(Object e) => getAppErrorMessage(e);
}
