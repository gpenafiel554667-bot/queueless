import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/data/models/ticket.dart';
import 'package:queueless/domain/queue_rules.dart';

Ticket ticket(String id, int seq,
        {bool priority = false, TicketStatus status = TicketStatus.waiting}) =>
    Ticket(
      id: id,
      placeId: 'p1',
      placeName: 'Test Place',
      ticketNo: 'A-${seq.toString().padLeft(3, '0')}',
      seq: seq,
      status: status,
      priority: priority,
    );

void main() {
  group('call order', () {
    test('priority customers come first, then by ticket number', () {
      final sorted = QueueRules.sortWaiting([
        ticket('a', 1),
        ticket('b', 2, priority: true),
        ticket('c', 3),
        ticket('d', 4, priority: true),
      ]);
      expect(sorted.map((t) => t.id), ['b', 'd', 'a', 'c']);
    });
  });

  group('people ahead', () {
    final waiting = [
      ticket('a', 1),
      ticket('b', 2, priority: true),
      ticket('c', 3),
      ticket('d', 4),
    ];

    test('a normal ticket counts priority tickets and earlier numbers', () {
      expect(QueueRules.peopleAhead(waiting[3], waiting), 3);
    });

    test('a priority ticket only counts earlier priority tickets', () {
      expect(QueueRules.peopleAhead(waiting[1], waiting), 0);
    });

    test('a ticket that is not waiting has nobody ahead', () {
      final called = ticket('a', 1, status: TicketStatus.called);
      expect(QueueRules.peopleAhead(called, waiting), 0);
    });
  });

  group('estimated wait', () {
    test('is people ahead times minutes per person', () {
      expect(QueueRules.estimatedWaitMinutes(3), 12);
      expect(QueueRules.estimatedWaitMinutes(3, minutesPerPerson: 10), 30);
      expect(QueueRules.estimatedWaitMinutes(0), 0);
    });
  });
}