
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/core/result.dart';
import 'package:queueless/data/models/place.dart';
import 'package:queueless/data/models/place_settings.dart';
import 'package:queueless/data/models/ticket.dart';
import 'package:queueless/data/repositories/admin_repository.dart';
import 'package:queueless/data/repositories/place_repository.dart';
import 'package:queueless/ui/admin/admin_view_model.dart';

Ticket ticket(
  String id,
  int seq, {
  bool priority = false,
  TicketStatus status = TicketStatus.waiting,
}) =>
    Ticket(
      id: id,
      placeId: 'p1',
      placeName: 'Test Place',
      ticketNo: 'A-${seq.toString().padLeft(3, '0')}',
      seq: seq,
      status: status,
      priority: priority,
    );

Place makePlace(String id) => Place(
      id: id,
      name: 'Place $id',
      address: 'Davao City',
      type: 'Barbershop',
      isOpen: true,
      nowServing: '-',
      waitingCount: 0,
    );

class FakeAdminRepository implements AdminRepository {
  final active = StreamController<List<Ticket>>();

  String? calledTicketId;
  final closed = <String>[];

  @override
  Stream<List<Ticket>> watchActive(String placeId) => active.stream;

  @override
  Future<Result<void>> call(String placeId, String ticketId) async {
    calledTicketId = ticketId;
    return const Ok<void>(null);
  }

  @override
  Future<Result<void>> close(
    String placeId,
    String ticketId,
    TicketStatus status,
  ) async {
    closed.add('$ticketId:${status.name}');
    return const Ok<void>(null);
  }

  @override
  Future<Result<void>> setOpen(String placeId, bool open) async =>
      const Ok<void>(null);

  @override
  Future<Result<void>> saveSettings(
    String placeId,
    PlaceSettings s,
  ) async =>
      const Ok<void>(null);

  @override
  Future<Result<void>> closeDay(String placeId) async =>
      const Ok<void>(null);
}

class FakePlaceRepository implements PlaceRepository {
  final places = StreamController<List<Place>>();

  @override
  Stream<List<Place>> watchPlaces() => places.stream;

  @override
  Stream<Place?> watchPlace(String id) =>
      Stream.value(makePlace(id));

  @override
  Future<Result<void>> seedIfEmpty() async =>
      const Ok<void>(null);
}

Future<void> settle() =>
    Future<void>.delayed(Duration.zero);

void main() {
  late FakeAdminRepository admin;
  late FakePlaceRepository places;
  late AdminViewModel vm;

  setUp(() async {
    admin = FakeAdminRepository();
    places = FakePlaceRepository();

    vm = AdminViewModel(
      admin: admin,
      places: places,
      allowedPlaceIds: const ['p1'],
    );

    places.places.add([
      makePlace('p1'),
      makePlace('p2'),
    ]);

    await settle();
  });

  tearDown(() => vm.dispose());

  test('shows only the places assigned to this admin', () {
    expect(vm.places.map((p) => p.id), ['p1']);
    expect(vm.selectedId, 'p1');
  });

  test('the next ticket is the priority customer first', () async {
    admin.active.add([
      ticket('a', 1),
      ticket('b', 2, priority: true),
      ticket('c', 3),
    ]);

    await settle();

    expect(vm.waiting.map((t) => t.id), ['b', 'a', 'c']);
    expect(vm.next!.id, 'b');
    expect(vm.canCallNext, isTrue);
  });

  test('Call Next sends the next ticket to the repository', () async {
    admin.active.add([
      ticket('a', 1),
      ticket('b', 2, priority: true),
    ]);

    await settle();

    await vm.callNext.execute();

    expect(admin.calledTicketId, 'b');
  });

  test('cannot call next while a ticket is being served', () async {
    admin.active.add([
      ticket('c', 1, status: TicketStatus.called),
      ticket('a', 2),
    ]);

    await settle();

    expect(vm.current!.id, 'c');
    expect(vm.canCallNext, isFalse);

    await vm.callNext.execute();

    expect(admin.calledTicketId, isNull);
    expect(vm.callNext.hasError, isTrue);
  });

  test('Done closes the ticket being served', () async {
    admin.active.add([
      ticket('c', 1, status: TicketStatus.called),
    ]);

    await settle();

    await vm.finishCurrent.execute();

    expect(admin.closed, ['c:done']);
  });

  test('flags a called ticket that has waited too long', () async {
    var now = DateTime(2026, 11, 20, 10, 0);

    final a = FakeAdminRepository();
    final p = FakePlaceRepository();

    final v = AdminViewModel(
      admin: a,
      places: p,
      allowedPlaceIds: const ['p1'],
      clock: () => now,
    );

    p.places.add([makePlace('p1')]);

    await settle();

    a.active.add([
      Ticket(
        id: 'c',
        placeId: 'p1',
        placeName: 'Test Place',
        ticketNo: 'A-001',
        seq: 1,
        status: TicketStatus.called,
        priority: false,
        calledAt: DateTime(2026, 11, 20, 9, 57),
      ),
    ]);

    await settle();

    expect(v.calledMinutes, 3);
    expect(v.noShowSuspected, isFalse);

    now = DateTime(2026, 11, 20, 10, 3);

    expect(v.calledMinutes, 6);
    expect(v.noShowSuspected, isTrue);

    v.dispose();
  });
}