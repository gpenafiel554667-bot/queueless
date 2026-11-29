import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/core/app_exception.dart';
import 'package:queueless/core/result.dart';
import 'package:queueless/data/models/app_user.dart';
import 'package:queueless/data/models/business.dart';
import 'package:queueless/data/models/place.dart';
import 'package:queueless/data/repositories/photo_repository.dart';
import 'package:queueless/data/repositories/place_repository.dart';
import 'package:queueless/data/repositories/super_admin_repository.dart';
import 'package:queueless/ui/super_admin/place_photos_view_model.dart';

const u1 = 'https://res.cloudinary.com/demo/image/upload/v1/queueless/places/a.jpg';
const u2 = 'https://res.cloudinary.com/demo/image/upload/v1/queueless/places/b.jpg';
const u3 = 'https://res.cloudinary.com/demo/image/upload/v1/queueless/places/c.jpg';
const u4 = 'https://res.cloudinary.com/demo/image/upload/v1/queueless/places/d.jpg';

Place makePlace(List<String> photos) => Place(
      id: 'p1',
      name: 'Test Place',
      address: 'Davao City',
      type: 'Barbershop',
      isOpen: true,
      nowServing: '-',
      waitingCount: 0,
      photoUrls: photos,
    );

class FakePhotoRepository implements PhotoRepository {
  Result<String?> next = const Ok<String?>(null);
  int calls = 0;

  @override
  Future<Result<String?>> pickAndUpload() async {
    calls++;
    return next;
  }
}

class FakeAdminRepository implements SuperAdminRepository {
  List<String>? saved;

  @override
  Stream<List<AppUser>> watchAdmins() => const Stream.empty();

  @override
  Future<Result<BusinessCreated>> createBusiness(NewBusiness b) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> addPlace(NewPlaceForOwner p) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> editPlace(PlaceEdit e) => throw UnimplementedError();

  @override
  Future<Result<void>> setSuspended(String placeId, bool suspended) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> setPhotos(String placeId, List<String> urls) async {
    saved = urls;
    return const Ok<void>(null);
  }
}

class FakePlaceRepository implements PlaceRepository {
  final place = StreamController<Place?>();

  @override
  Stream<List<Place>> watchPlaces() => const Stream.empty();

  @override
  Stream<Place?> watchPlace(String id) => place.stream;

  @override
  Future<Result<void>> seedIfEmpty() async => const Ok<void>(null);
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakePhotoRepository photos;
  late FakeAdminRepository admin;
  late FakePlaceRepository places;
  late PlacePhotosViewModel vm;

  setUp(() {
    photos = FakePhotoRepository();
    admin = FakeAdminRepository();
    places = FakePlaceRepository();
    vm = PlacePhotosViewModel(
        placeId: 'p1', photos: photos, admin: admin, places: places);
  });

  tearDown(() => vm.dispose());

  test('adds a new photo after the existing ones', () async {
    places.place.add(makePlace([u1]));
    await settle();
    photos.next = const Ok<String?>(u2);
    await vm.add.execute();
    expect(admin.saved, [u1, u2]);
    expect(vm.add.completed, isTrue);
  });

  test('does nothing when the person cancels the picker', () async {
    places.place.add(makePlace([u1]));
    await settle();
    photos.next = const Ok<String?>(null);
    await vm.add.execute();
    expect(admin.saved, isNull);
    expect(vm.add.hasError, isFalse);
  });

  test('cannot add beyond the limit, and never opens the picker', () async {
    places.place.add(makePlace([u1, u2, u3, u4]));
    await settle();
    expect(vm.canAdd, isFalse);
    await vm.add.execute();
    expect(vm.add.hasError, isTrue);
    expect(photos.calls, 0);
    expect(admin.saved, isNull);
  });

  test('a failed upload shows an error and saves nothing', () async {
    places.place.add(makePlace([u1]));
    await settle();
    photos.next = const Failure<String?>(AppException('upload failed'));
    await vm.add.execute();
    expect(vm.add.hasError, isTrue);
    expect(admin.saved, isNull);
  });

  test('removes a photo', () async {
    places.place.add(makePlace([u1, u2]));
    await settle();
    await vm.remove.execute(u1);
    expect(admin.saved, [u2]);
  });

  test('makes a photo the main one', () async {
    places.place.add(makePlace([u1, u2, u3]));
    await settle();
    await vm.makeMain.execute(u3);
    expect(admin.saved, [u3, u1, u2]);
  });
}