
import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/data/models/place.dart';
import 'package:queueless/domain/queue_rules.dart';

Place makePlace({String? serveDate}) => Place(
      id: 'p',
      name: 'Test Place',
      address: 'Davao City',
      type: 'Clinic',
      isOpen: true,
      nowServing: '-',
      waitingCount: 3,
      serviceMinutes: 5,
      maxQueue: 3,
      servedToday: 7,
      skippedToday: 2,
      waitTotal: 60,
      waitSamples: 6,
      serviceTotal: 40,
      serviceSamples: 8,
      serveDate: serveDate,
    );

void main() {
  group('joining the queue', () {
    test('an open place with room accepts customers', () {
      expect(
        QueueRules.joinBlockReason(
          isOpen: true,
          suspended: false,
          waiting: 2,
          maxQueue: 5,
        ),
        isNull,
      );
    });

    test('a suspended business blocks joining even if open', () {
      expect(
        QueueRules.joinBlockReason(
          isOpen: true,
          suspended: true,
          waiting: 0,
          maxQueue: 0,
        ),
        isNotNull,
      );
    });

    test('a closed place blocks joining', () {
      expect(
        QueueRules.joinBlockReason(
          isOpen: false,
          suspended: false,
          waiting: 0,
          maxQueue: 0,
        ),
        isNotNull,
      );
    });

    test('a full queue blocks joining, and 0 means no limit', () {
      expect(
        QueueRules.joinBlockReason(
          isOpen: true,
          suspended: false,
          waiting: 10,
          maxQueue: 10,
        ),
        isNotNull,
      );

      expect(
        QueueRules.joinBlockReason(
          isOpen: true,
          suspended: false,
          waiting: 999,
          maxQueue: 0,
        ),
        isNull,
      );
    });
  });

  group('daily ticket numbers', () {
    test('are padded to three digits', () {
      expect(QueueRules.ticketNumber('B', 1), equals('B-001'));
      expect(QueueRules.ticketNumber('A', 27), equals('A-027'));
      expect(QueueRules.ticketNumber('A', 142), equals('A-142'));
    });
  });

  group('settings', () {
    test('accept sensible values', () {
      expect(
        QueueRules.validateSettings(
          serviceMinutes: 10,
          maxQueue: 0,
        ),
        isNull,
      );
    });

    test('reject values out of range', () {
      expect(
        QueueRules.validateSettings(
          serviceMinutes: 0,
          maxQueue: 0,
        ),
        isNotNull,
      );

      expect(
        QueueRules.validateSettings(
          serviceMinutes: 500,
          maxQueue: 0,
        ),
        isNotNull,
      );

      expect(
        QueueRules.validateSettings(
          serviceMinutes: 5,
          maxQueue: -1,
        ),
        isNotNull,
      );
    });
  });

  group('averages', () {
    test('no samples gives no average', () {
      expect(QueueRules.average(0, 0), isNull);
    });

    test('rounds to whole minutes', () {
      expect(QueueRules.average(30, 4), equals(8));
    });

    test('time between two moments is never negative', () {
      final t = DateTime(2026, 11, 19, 10, 0);

      expect(
        QueueRules.minutesBetween(
          t,
          t.add(const Duration(minutes: 12)),
        ),
        equals(12),
      );

      expect(
        QueueRules.minutesBetween(
          t,
          t.subtract(const Duration(minutes: 5)),
        ),
        equals(0),
      );
    });
  });

  group('place numbers', () {
    final today = Place.dayKey(DateTime.now());

    final yesterday = Place.dayKey(
      DateTime.now().subtract(const Duration(days: 1)),
    );

    test('today’s statistics are shown', () {
      final p = makePlace(serveDate: today);

      expect(p.servedTodayCount, equals(7));
      expect(p.skippedTodayCount, equals(2));
      expect(p.avgWaitMinutes, equals(10));
      expect(p.avgServiceMinutes, equals(5));
    });

    test('statistics from another day are hidden', () {
      final p = makePlace(serveDate: yesterday);

      expect(p.servedTodayCount, equals(0));
      expect(p.avgWaitMinutes, isNull);
    });

    test('the estimated wait uses the place’s service time', () {
      expect(makePlace().estimatedMinutes, equals(15));
    });

    test('the queue is full when waiting reaches the maximum', () {
      expect(makePlace().isFull, isTrue);
    });

    test('a suspended place is not accepting customers', () {
      const p = Place(
        id: 'p',
        name: 'Test',
        address: 'Davao City',
        type: 'Clinic',
        isOpen: true,
        nowServing: '-',
        waitingCount: 0,
        suspended: true,
      );

      expect(p.acceptingQueue, isFalse);
    });
  });

  group('no-show hint', () {
    test('is not a no-show before the limit', () {
      expect(QueueRules.isNoShow(0), isFalse);

      expect(
        QueueRules.isNoShow(QueueRules.noShowMinutes - 1),
        isFalse,
      );
    });

    test('is a no-show at or after the limit', () {
      expect(
        QueueRules.isNoShow(QueueRules.noShowMinutes),
        isTrue,
      );

      expect(QueueRules.isNoShow(30), isTrue);
    });

    test('an unknown time is never a no-show', () {
      expect(QueueRules.isNoShow(null), isFalse);
    });

    test('a different limit can be used', () {
      expect(
        QueueRules.isNoShow(2, threshold: 2),
        isTrue,
      );

      expect(
        QueueRules.isNoShow(1, threshold: 2),
        isFalse,
      );
    });
  });
}
