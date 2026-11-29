import '../data/models/ticket.dart';

/// The business rules of the queue, kept in one place so that the customer
/// screens, the admin screens, and the services always agree.
class QueueRules {
  const QueueRules._();

  static const defaultServiceMinutes = 4;
  static const maxServiceMinutes = 120;
  static const maxQueueLimit = 500;

  /// BR-04: priority customers first, then by ticket number.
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

  /// BR-10: estimated wait = people ahead times minutes per person.
  static int estimatedWaitMinutes(int peopleAhead,
          {int minutesPerPerson = defaultServiceMinutes}) =>
      peopleAhead * minutesPerPerson;

  /// BR-08: ticket numbers restart every day, for example A-001.
  static String ticketNumber(String prefix, int dayCount) =>
      '$prefix-${dayCount.toString().padLeft(3, '0')}';

  /// BR-05 and BR-09: why a customer cannot join, or null if they can.
  static String? joinBlockReason({
    required bool isOpen,
    required bool suspended,
    required int waiting,
    required int maxQueue,
  }) {
    if (suspended) return 'This business is not taking customers right now.';
    if (!isOpen) return 'This place is closed right now.';
    if (maxQueue > 0 && waiting >= maxQueue) {
      return 'The queue is full right now. Please try again later.';
    }
    return null;
  }

  static int minutesBetween(DateTime from, DateTime to) {
    final m = to.difference(from).inMinutes;
    return m < 0 ? 0 : m;
  }
    /// A called customer who has not come after this many minutes may be a no-show.
  static const noShowMinutes = 5;

  static bool isNoShow(int? minutesSinceCalled,
          {int threshold = noShowMinutes}) =>
      minutesSinceCalled != null && minutesSinceCalled >= threshold;

  static int? average(int total, int samples) =>
      samples <= 0 ? null : (total / samples).round();

  static String? validateSettings(
      {required int serviceMinutes, required int maxQueue}) {
    if (serviceMinutes < 1 || serviceMinutes > maxServiceMinutes) {
      return 'Average service time must be 1 to $maxServiceMinutes minutes.';
    }
    if (maxQueue < 0 || maxQueue > maxQueueLimit) {
      return 'Maximum queue size must be 0 (no limit) to $maxQueueLimit.';
    }
    return null;
  }
}