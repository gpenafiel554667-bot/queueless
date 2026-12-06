import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:queueless/core/result.dart';
import 'package:queueless/data/models/place.dart';
import 'package:queueless/data/models/place_settings.dart';
import 'package:queueless/data/models/ticket.dart';
import 'package:queueless/data/repositories/admin_repository.dart';
import 'package:queueless/data/repositories/place_repository.dart';
import 'package:queueless/ui/admin/admin_view_model.dart';
import 'package:queueless/ui/admin/manage_queue_screen.dart';

Ticket ticket(
  String id,
  int seq, {
  bool priority = false,
  TicketStatus status = TicketStatus.waiting,
  DateTime? calledAt,
}) => Ticket(
  id: id,
  placeId: 'p1',
  placeName: 'Test Place',
  ticketNo: 'A-${seq.toString().padLeft(3, '0')}',
  seq: seq,
  status: status,
  priority: priority,
  calledAt: calledAt,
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
  Future<Result<void>> saveSettings(String placeId, PlaceSettings s) async =>
      const Ok<void>(null);

  @override
  Future<Result<void>> savePhotos(String placeId, List<String> urls) async =>
      const Ok<void>(null);

  @override
  Future<Result<void>> closeDay(String placeId) async => const Ok<void>(null);
}

class FakePlaceRepository implements PlaceRepository {
  final places = StreamController<List<Place>>();

  @override
  Stream<List<Place>> watchPlaces() => places.stream;

  @override
  Stream<Place?> watchPlace(String id) => Stream.value(makePlace(id));

  @override
  Future<Result<void>> seedIfEmpty() async => const Ok<void>(null);
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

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

    places.places.add([makePlace('p1'), makePlace('p2')]);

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
    admin.active.add([ticket('a', 1), ticket('b', 2, priority: true)]);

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
    admin.active.add([ticket('c', 1, status: TicketStatus.called)]);

    await settle();

    await vm.finishCurrent.execute();

    expect(admin.closed, ['c:done']);
  });

  testWidgets('Manage Queue shows Done, the no-show hint, and ranked tickets', (
    tester,
  ) async {
    admin.active.add([
      ticket(
        'current',
        1,
        status: TicketStatus.called,
        calledAt: DateTime.now().subtract(const Duration(minutes: 6)),
      ),
      ticket('first', 2),
      ticket('second', 3, priority: true),
    ]);
    await tester.pump();

    await tester.pumpWidget(
      ChangeNotifierProvider<AdminViewModel>.value(
        value: vm,
        child: const MaterialApp(home: ManageQueueScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(
      find.textContaining('If they are not here, tap Skip.'),
      findsOneWidget,
    );
    expect(find.text('Call Next A-002'), findsNothing);
  });

  testWidgets('Manage Queue fits a 360x640 screen at large text scales', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    admin.active.add([
      ticket(
        'current',
        1,
        status: TicketStatus.called,
        calledAt: DateTime.now().subtract(const Duration(minutes: 6)),
      ),
      ticket('first', 2),
      ticket('second', 3, priority: true),
    ]);
    await tester.pump();

    for (final scale in [1.5, 2.0]) {
      await tester.pumpWidget(
        ChangeNotifierProvider<AdminViewModel>.value(
          value: vm,
          child: MaterialApp(
            theme: ThemeData(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: const ManageQueueScreen(),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Done'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'text scale $scale');
    }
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
