part of 'support_bloc.dart';

@immutable
abstract class SupportState {}

class SupportInitial extends SupportState {}

// --- Tickets list ---
class TicketsLoadingState extends SupportState {}

class TicketsLoadedState extends SupportState {
  final SupportTicketPage page;
  final int currentPage;
  final bool silent;

  TicketsLoadedState({
    required this.page,
    this.currentPage = 1,
    this.silent = false,
  });
}

class TicketsErrorState extends SupportState {
  final String message;
  TicketsErrorState(this.message);
}

// --- Ticket detail ---
class TicketDetailLoadingState extends SupportState {}

class TicketDetailLoadedState extends SupportState {
  final SupportTicket ticket;
  final bool silent;

  TicketDetailLoadedState(this.ticket, {this.silent = false});
}

class TicketDetailErrorState extends SupportState {
  final String message;
  TicketDetailErrorState(this.message);
}

// --- Create ticket ---
class CreateTicketLoadingState extends SupportState {}

class CreateTicketSuccessState extends SupportState {
  final SupportTicket ticket;
  CreateTicketSuccessState(this.ticket);
}

class CreateTicketErrorState extends SupportState {
  final String message;
  CreateTicketErrorState(this.message);
}

// --- Send reply ---
class SendReplyLoadingState extends SupportState {}

class SendReplySuccessState extends SupportState {}

class SendReplyErrorState extends SupportState {
  final String message;
  SendReplyErrorState(this.message);
}

// --- Close ticket ---
class CloseTicketLoadingState extends SupportState {}

class CloseTicketSuccessState extends SupportState {}

class CloseTicketErrorState extends SupportState {
  final String message;
  CloseTicketErrorState(this.message);
}

// --- Unread count ---
class UnreadCountLoadedState extends SupportState {
  final int unreadCount;
  UnreadCountLoadedState(this.unreadCount);
}
