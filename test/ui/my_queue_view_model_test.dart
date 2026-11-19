import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/core/result.dart';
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
  String? leftTicketId;

  @override
  Stream<Ticket?> watchMyActiveTicket() => mine.stream;

  @override
  Stream<List<Ticket>> watchWaiting(String placeId) => waiting.stream;

  @override
  Future<Result<void>> leaveQueue(String ticketId) async {
    leftTicketId = ticketId;
    return const Ok<void>(null);
  }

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

  setUp(() {
    queues = FakeQueueRepository();
    vm = MyQueueViewModel(queues: queues, places: FakePlaceRepository());
  });

  tearDown(() => vm.dispose());

  test('starts loading, then shows no ticket when not in a queue', () async {
    expect(vm.loading, isTrue);
    queues.mine.add(null);
    await settle();
    expect(vm.loading, isFalse);
    expect(vm.ticket, isNull);
    expect(vm.peopleAhead, 0);
  });

  test('counts priority customers and earlier numbers ahead of me', () async {
    final me = ticket('me', 4);
    queues.mine.add(me);
    await settle();
    queues.waiting.add([
      ticket('a', 1),
      ticket('b', 2, priority: true),
      me,
      ticket('z', 9),
    ]);
    await settle();
    expect(vm.peopleAhead, 2);
    expect(vm.estimatedMinutes, 8);
    expect(vm.canLeave, isTrue);
  });

  test('a called ticket has nobody ahead and can still leave', () async {
    queues.mine.add(ticket('me', 4, status: TicketStatus.called));
    await settle();
    expect(vm.peopleAhead, 0);
    expect(vm.canLeave, isTrue);
  });

  test('a finished ticket cannot leave', () async {
    queues.mine.add(ticket('me', 4, status: TicketStatus.done));
    await settle();
    expect(vm.canLeave, isFalse);
    expect(vm.isFinished, isTrue);
  });

  test('leaving the queue sends my ticket id to the repository', () async {
    queues.mine.add(ticket('me', 4));
    await settle();
    await vm.leave.execute();
    expect(queues.leftTicketId, 'me');
    expect(vm.leave.completed, isTrue);
  });
}