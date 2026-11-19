import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/core/result.dart';
import 'package:queueless/data/models/app_alert.dart';
import 'package:queueless/data/models/place.dart';
import 'package:queueless/data/models/ticket.dart';
import 'package:queueless/data/repositories/place_repository.dart';
import 'package:queueless/data/repositories/queue_repository.dart';
import 'package:queueless/ui/queue/my_queue_view_model.dart';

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

class FakeQueueRepository implements QueueRepository {
  final mine = StreamController<Ticket?>();
  final waiting = StreamController<List<Ticket>>();

  @override
  Stream<Ticket?> watchMyActiveTicket() => mine.stream;

  @override
  Stream<List<Ticket>> watchWaiting(String placeId) => waiting.stream;

  @override
  Future<Result<void>> leaveQueue(String ticketId) async =>
      const Ok<void>(null);

  @override
  Future<void> clearActive() async {}

  @override
  Future<Result<Ticket>> joinQueue(String placeId, {bool priority = false}) =>
      throw UnimplementedError();
}

class FakePlaceRepository implements PlaceRepository {
  @override
  Stream<List<Place>> watchPlaces() => const Stream.empty();

  @override
  Stream<Place?> watchPlace(String id) => Stream.value(const Place(
        id: 'p1',
        name: 'Test Place',
        address: 'Davao City',
        type: 'Barbershop',
        isOpen: true,
        nowServing: 'A-001',
        waitingCount: 3,
      ));

  @override
  Future<Result<void>> seedIfEmpty() async => const Ok<void>(null);
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeQueueRepository queues;
  late MyQueueViewModel vm;
  late List<AppAlert> got;

  setUp(() {
    queues = FakeQueueRepository();
    vm = MyQueueViewModel(queues: queues, places: FakePlaceRepository());
    got = [];
    vm.alerts.listen(got.add);
  });

  tearDown(() => vm.dispose());

  test('sends Almost your turn once, when people ahead reaches the setting',
      () async {
    vm.alertAhead = 2;
    final me = ticket('me', 5);
    queues.mine.add(me);
    await settle();

    queues.waiting.add([ticket('a', 1), ticket('b', 2), ticket('c', 3), me]);
    await settle();
    expect(got, isEmpty);

    queues.waiting.add([ticket('b', 2), ticket('c', 3), me]);
    await settle();
    expect(got.single.kind, AlertKind.almost);

    queues.waiting.add([ticket('c', 3), me]);
    await settle();
    expect(got.length, 1);
  });

  test('does not alert before the waiting list has loaded', () async {
    queues.mine.add(ticket('me', 5));
    await settle();
    expect(got, isEmpty);
  });

  test('a larger setting alerts earlier', () async {
    vm.alertAhead = 3;
    final me = ticket('me', 5);
    queues.mine.add(me);
    await settle();
    queues.waiting.add([ticket('a', 1), ticket('b', 2), ticket('c', 3), me]);
    await settle();
    expect(got.single.kind, AlertKind.almost);
  });

  test('sends It is your turn when the ticket is called', () async {
    queues.mine.add(ticket('me', 5));
    await settle();
    queues.mine.add(ticket('me', 5, status: TicketStatus.called));
    await settle();
    expect(got.map((a) => a.kind), [AlertKind.called]);
  });

  test('tells the customer when the ticket is skipped', () async {
    queues.mine.add(ticket('me', 5));
    await settle();
    queues.mine.add(ticket('me', 5, status: TicketStatus.skipped));
    await settle();
    expect(got.map((a) => a.kind), [AlertKind.skipped]);
  });
}