import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/core/result.dart';
import 'package:queueless/data/models/place.dart';
import 'package:queueless/data/repositories/place_repository.dart';
import 'package:queueless/ui/home/home_view_model.dart';

Place place(String id, String name, String type) => Place(
      id: id,
      name: name,
      address: 'Davao City',
      type: type,
      isOpen: true,
      nowServing: '-',
      waitingCount: 0,
    );

class FakePlaceRepository implements PlaceRepository {
  final places = StreamController<List<Place>>();

  @override
  Stream<List<Place>> watchPlaces() => places.stream;

  @override
  Stream<Place?> watchPlace(String id) => const Stream.empty();

  @override
  Future<Result<void>> seedIfEmpty() async => const Ok<void>(null);
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakePlaceRepository repo;
  late HomeViewModel vm;

  setUp(() {
    repo = FakePlaceRepository();
    vm = HomeViewModel(repo);
  });

  tearDown(() => vm.dispose());

  test('filter chips come from the types that exist, without duplicates',
      () async {
    repo.places.add([
      place('1', 'A', 'Parlor'),
      place('2', 'B', 'Clinic'),
      place('3', 'C', 'clinic'),
      place('4', 'D', 'Barbershop'),
    ]);
    await settle();
    expect(vm.filters, ['All', 'Barbershop', 'Clinic', 'Parlor']);
  });

  test('a custom type works as a filter, ignoring case', () async {
    repo.places.add([
      place('1', 'A', 'Pharmacy'),
      place('2', 'B', 'Clinic'),
      place('3', 'C', 'clinic'),
    ]);
    await settle();
    vm.setFilter('Clinic');
    expect(vm.places.map((p) => p.id), ['2', '3']);
    vm.setFilter('All');
    expect(vm.places.length, 3);
  });

  test('the filter goes back to All when that type no longer exists',
      () async {
    repo.places.add([place('1', 'A', 'Parlor'), place('2', 'B', 'Clinic')]);
    await settle();
    vm.setFilter('Parlor');
    expect(vm.filter, 'Parlor');

    repo.places.add([place('2', 'B', 'Clinic')]);
    await settle();
    expect(vm.filter, 'All');
    expect(vm.places.length, 1);
  });

  test('search and filter work together', () async {
    repo.places.add([
      place('1', 'Orlandgee Parlor', 'Parlor'),
      place('2', 'Davao Clinic', 'Clinic'),
    ]);
    await settle();
    vm.setQuery('orland');
    expect(vm.places.map((p) => p.id), ['1']);
  });
}