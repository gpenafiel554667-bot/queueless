import '../data/models/ticket.dart';

/// The business rules of the queue, kept in one place so that the customer
/// screens and the admin screens always agree.
class QueueRules {
  const QueueRules._();

  static const defaultServiceMinutes = 4;

  /// Calling order (BR-04): priority customers first, then by ticket number.
  static int compareCallOrder(Ticket a, Ticket b) {
    if (a.priority != b.priority) return a.priority ? -1 : 1;
    return a.seq.compareTo(b.seq);
  }

  static List<Ticket> sortWaiting(Iterable<Ticket> tickets) =>
      tickets.toList()..sort(compareCallOrder);

  /// How many waiting tickets will be called before [mine].
  static int peopleAhead(Ticket mine, Iterable<Ticket> waiting) {
    if (mine.status != TicketStatus.waiting) return 0;
    return waiting
        .where((w) => w.id != mine.id && compareCallOrder(w, mine) < 0)
        .length;
  }

  /// Estimated wait (BR-10): people ahead times minutes per person.
  static int estimatedWaitMinutes(int peopleAhead,
          {int minutesPerPerson = defaultServiceMinutes}) =>
      peopleAhead * minutesPerPerson;
}