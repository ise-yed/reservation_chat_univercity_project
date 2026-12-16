part of 'support_bloc.dart';

@immutable
abstract class SupportEvent {}

class LoadTicketsEvent extends SupportEvent {
  final String? statusFilter;
  LoadTicketsEvent({this.statusFilter});
}

class RefreshTicketsEvent extends SupportEvent {
  final String? statusFilter;
  RefreshTicketsEvent({this.statusFilter});
}

class CreateTicketEvent extends SupportEvent {
  final String subject;
  final String message;
  CreateTicketEvent({required this.subject, required this.message});
}

class LoadTicketDetailEvent extends SupportEvent {
  final String ticketId;
  LoadTicketDetailEvent(this.ticketId);
}

class RefreshTicketDetailEvent extends SupportEvent {
  final String ticketId;
  RefreshTicketDetailEvent(this.ticketId);
}

class SendReplyEvent extends SupportEvent {
  final String ticketId;
  final String body;
  SendReplyEvent({required this.ticketId, required this.body});
}

class CloseTicketEvent extends SupportEvent {
  final String ticketId;
  CloseTicketEvent(this.ticketId);
}

class LoadUnreadCountEvent extends SupportEvent {}
