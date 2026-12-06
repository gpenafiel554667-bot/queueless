// ignore_for_file: prefer_initializing_formals
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/app_exception.dart';
import '../../core/command.dart';
import '../../core/result.dart';
import '../../data/models/place.dart';
import '../../data/repositories/photo_repository.dart';
import '../../data/repositories/place_repository.dart';
import '../../domain/photo_rules.dart';

typedef PlacePhotoSaver = Future<Result<void>> Function(
  String placeId,
  List<String> urls,
);

class PlacePhotosViewModel extends ChangeNotifier {
  PlacePhotosViewModel({
    required this.placeId,
    required PhotoRepository photos,
    required PlacePhotoSaver savePhotos,
    required PlaceRepository places,
  }) : _photos = photos,
       _savePhotos = savePhotos {
    add = Command0<void>(_add);
    remove = Command1<void, String>(_remove);
    makeMain = Command1<void, String>(_makeMain);
    _sub = places
        .watchPlace(placeId)
        .listen(
          (p) {
            _place = p;
            _loading = false;
            _error = null;
            notifyListeners();
          },
          onError: (_) {
            _loading = false;
            _error = 'Could not load this place. Check your internet.';
            notifyListeners();
          },
        );
  }

  final String placeId;
  final PhotoRepository _photos;
  final PlacePhotoSaver _savePhotos;
  late final Command0<void> add;
  late final Command1<void, String> remove;
  late final Command1<void, String> makeMain;

  StreamSubscription<Place?>? _sub;
  Place? _place;
  bool _loading = true;
  String? _error;

  Place? get place => _place;
  List<String> get photos => _place?.photoUrls ?? const [];
  bool get loading => _loading;
  String? get error => _error;
  bool get canAdd => PhotoRules.canAdd(photos.length);

  Future<Result<void>> _add() async {
    final p = _place;
    if (p == null) {
      return const Failure<void>(AppException('The place is not loaded yet.'));
    }
    if (!PhotoRules.canAdd(p.photoUrls.length)) {
      return Failure<void>(
        AppException(
          'You can add up to ${PhotoRules.maxPhotos} photos. Remove one first.',
        ),
      );
    }

    final r = await _photos.pickAndUpload();
    if (r is Failure<String?>) return Failure<void>(r.error);
    final url = (r as Ok<String?>).value;
    if (url == null) return const Ok<void>(null); // the person cancelled

    final latest = _place ?? p;
    return _savePhotos(placeId, PhotoRules.add(latest.photoUrls, url));
  }

  Future<Result<void>> _remove(String url) =>
      _savePhotos(placeId, PhotoRules.remove(photos, url));

  Future<Result<void>> _makeMain(String url) =>
      _savePhotos(placeId, PhotoRules.makeMain(photos, url));

  @override
  void dispose() {
    _sub?.cancel();
    add.dispose();
    remove.dispose();
    makeMain.dispose();
    super.dispose();
  }
}
