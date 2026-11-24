import '../models/ticket.dart';
import '../services/history_service.dart';

class HistoryRepository {
  HistoryRepository(this._service);
  final HistoryService _service;

  static const _finished = {
    TicketStatus.done,
    TicketStatus.skipped,
    TicketStatus.removed,
  };

  /// Finished tickets only, newest first, at most [limit].
  static List<Ticket> prepare(Iterable<Ticket> all, {int limit = 50}) {
    final list = all.where((t) => _finished.contains(t.status)).toList();
    list.sort((a, b) {
      final x = a.joinedAt, y = b.joinedAt;
      if (x == null && y == null) return 0;
      if (x == null) return -1;
      if (y == null) return 1;
      return y.compareTo(x);
    });
    return list.take(limit).toList();
  }

  Stream<List<Ticket>> watchMyHistory({int limit = 50}) => _service
      .watchMyTickets()
      .map((l) => prepare(l.map(Ticket.fromMap), limit: limit));
}