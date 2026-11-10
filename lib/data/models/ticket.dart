enum TicketStatus { waiting, called, done, skipped, removed }

class Ticket {
  const Ticket({
    required this.id,
    required this.placeId,
    required this.placeName,
    required this.ticketNo,
    required this.seq,
    required this.status,
    required this.priority,
    this.joinedAt,
  });

  final String id, placeId, placeName, ticketNo;
  final int seq;
  final TicketStatus status;
  final bool priority;
  final DateTime? joinedAt;

  factory Ticket.fromMap(Map<String, dynamic> m) => Ticket(
        id: m['id'] as String,
        placeId: (m['placeId'] ?? '') as String,
        placeName: (m['placeName'] ?? '') as String,
        ticketNo: (m['ticketNo'] ?? '') as String,
        seq: ((m['seq'] ?? 0) as num).toInt(),
        status: TicketStatus.values.firstWhere(
          (s) => s.name == m['status'],
          orElse: () => TicketStatus.waiting,
        ),
        priority: (m['priority'] ?? false) as bool,
        joinedAt: m['joinedAt'] as DateTime?,
      );
}