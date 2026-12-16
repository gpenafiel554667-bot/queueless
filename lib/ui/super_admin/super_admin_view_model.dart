// ignore_for_file: prefer_initializing_formals
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/app_exception.dart';
import '../../core/command.dart';
import '../../core/result.dart';
import '../../data/models/app_user.dart';
import '../../data/models/business_application.dart';
import '../../data/models/business.dart';
import '../../data/models/place.dart';
import '../../data/repositories/place_repository.dart';
import '../../data/repositories/super_admin_repository.dart';
import '../../domain/business_types.dart';

class SuperAdminViewModel extends ChangeNotifier {
  SuperAdminViewModel({
    required SuperAdminRepository repo,
    required PlaceRepository places,
  }) : _repo = repo,
       _places = places {
    addPlace = Command1<void, NewPlaceForOwner>(_addPlace);
    editPlace = Command1<void, PlaceEdit>(_editPlace);
    setSuspended = Command1<void, (String, bool)>(
      (a) => _repo.setSuspended(a.$1, a.$2),
    );
    reviewBusinessApplication = Command1<void, (String, bool)>(
      (a) => _reviewBusinessApplication(a.$1, a.$2),
    );

    _placeSub = _places.watchPlaces().listen(
      (p) {
        _all = p;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (_) {
        _loading = false;
        _error = 'Could not load businesses. Check your internet.';
        notifyListeners();
      },
    );
    _adminSub = _repo.watchAdmins().listen((a) {
      _admins = a;
      notifyListeners();
    }, onError: (_) {});
    _applicationSub = _repo.watchBusinessApplications().listen(
      (items) {
        _applications = items;
        _applicationsLoading = false;
        _applicationError = null;
        notifyListeners();
      },
      onError: (_) {
        _applicationsLoading = false;
        _applicationError = 'Could not load business applications.';
        notifyListeners();
      },
    );
  }

  final SuperAdminRepository _repo;
  final PlaceRepository _places;
  late final Command1<void, NewPlaceForOwner> addPlace;
  late final Command1<void, PlaceEdit> editPlace;
  late final Command1<void, (String, bool)> setSuspended;
  late final Command1<void, (String, bool)> reviewBusinessApplication;

  StreamSubscription<List<Place>>? _placeSub;
  StreamSubscription<List<AppUser>>? _adminSub;
  StreamSubscription<List<BusinessApplication>>? _applicationSub;
  List<Place> _all = [];
  List<AppUser> _admins = [];
  List<BusinessApplication> _applications = [];
  bool _applicationsLoading = true;
  String? _applicationError;
  bool _loading = true;
  String? _error;

  List<Place> get places => _all;
  List<AppUser> get owners => List.unmodifiable(_admins);
  List<BusinessApplication> get applications =>
      List.unmodifiable(_applications);
  bool get applicationsLoading => _applicationsLoading;
  String? get applicationError => _applicationError;
  bool get loading => _loading;
  String? get error => _error;

  List<AppUser> ownersOf(String placeId) =>
      _admins.where((a) => a.placeIds.contains(placeId)).toList();

  String? _validatePlace(String name, String address, String type) {
    if (name.trim().isEmpty) return 'Enter the business name.';
    if (address.trim().isEmpty) return 'Enter the business address.';
    final typeError = BusinessTypes.validate(type);
    if (typeError != null) return typeError;
    return null;
  }

  Future<Result<void>> _addPlace(NewPlaceForOwner p) async {
    if (p.ownerUid.isEmpty) {
      return const Failure<void>(AppException('Choose the owner first.'));
    }
    final problem = _validatePlace(p.name, p.address, p.type);
    if (problem != null) return Failure<void>(AppException(problem));
    return _repo.addPlace(p);
  }

  Future<Result<void>> _editPlace(PlaceEdit e) async {
    final problem = _validatePlace(e.name, e.address, e.type);
    if (problem != null) return Failure<void>(AppException(problem));
    return _repo.editPlace(e);
  }

  Future<Result<void>> _reviewBusinessApplication(
    String ownerUid,
    bool approve,
  ) {
    if (ownerUid.trim().isEmpty) {
      return Future.value(
        const Failure<void>(AppException('Choose an application first.')),
      );
    }
    return _repo.reviewBusinessApplication(ownerUid, approve);
  }

  @override
  void dispose() {
    _placeSub?.cancel();
    _adminSub?.cancel();
    _applicationSub?.cancel();
    addPlace.dispose();
    editPlace.dispose();
    setSuspended.dispose();
    reviewBusinessApplication.dispose();
    super.dispose();
  }
}
