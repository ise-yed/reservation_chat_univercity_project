class SupportTicketMessage {
  final String id;
  final String senderId;
  final String senderEmail;
  final String senderName;
  final String senderRole; // 'user' | 'admin'
  final String body;
  final DateTime createdAt;

  const SupportTicketMessage({
    required this.id,
    required this.senderId,
    required this.senderEmail,
    required this.senderName,
    required this.senderRole,
    required this.body,
    required this.createdAt,
  });

  bool get isUser => senderRole == 'user';
  bool get isAdmin => senderRole == 'admin';

  factory SupportTicketMessage.fromJson(Map<String, dynamic> json) {
    return SupportTicketMessage(
      id: (json['id'] ?? '').toString(),
      senderId: (json['sender_id'] ?? '').toString(),
      senderEmail: (json['sender_email'] ?? '').toString(),
      senderName: (json['sender_name'] ?? '').toString(),
      senderRole: (json['sender_role'] ?? 'user').toString(),
      body: (json['body'] ?? '').toString(),
      createdAt: _parseDate(json['created_at']),
    );
  }

  static DateTime _parseDate(dynamic v) {
    if (v == null) return DateTime.now();
    try {
      return DateTime.parse(v.toString()).toLocal();
    } catch (_) {
      return DateTime.now();
    }
  }
}

class SupportTicket {
  final String id;
  final String subject;
  final String status; // 'open' | 'answered' | 'closed'
  final bool unread;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<SupportTicketMessage> messages;

  const SupportTicket({
    required this.id,
    required this.subject,
    required this.status,
    required this.unread,
    required this.createdAt,
    required this.updatedAt,
    this.messages = const [],
  });

  bool get isOpen => status == 'open';
  bool get isAnswered => status == 'answered';
  bool get isClosed => status == 'closed';

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    final rawMessages = json['messages'];
    final List<SupportTicketMessage> msgs = rawMessages is List
        ? rawMessages
            .map((e) => SupportTicketMessage.fromJson(e as Map<String, dynamic>))
            .toList()
        : [];

    return SupportTicket(
      id: (json['id'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      status: (json['status'] ?? 'open').toString(),
      unread: json['unread'] == true,
      createdAt: SupportTicketMessage._parseDate(json['created_at']),
      updatedAt: SupportTicketMessage._parseDate(json['updated_at']),
      messages: msgs,
    );
  }
}

class SupportTicketPage {
  final List<SupportTicket> results;
  final int count;
  final String? next;
  final String? previous;

  const SupportTicketPage({
    required this.results,
    required this.count,
    this.next,
    this.previous,
  });

  bool get hasNext => next != null;

  factory SupportTicketPage.fromJson(Map<String, dynamic> json) {
    final raw = json['results'] as List? ?? [];
    return SupportTicketPage(
      results: raw
          .map((e) => SupportTicket.fromJson(e as Map<String, dynamic>))
          .toList(),
      count: (json['count'] as num?)?.toInt() ?? 0,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
    );
  }
}
