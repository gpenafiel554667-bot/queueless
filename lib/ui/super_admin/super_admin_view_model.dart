// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/app_exception.dart';
import '../../core/command.dart';
import '../../core/result.dart';
import '../../data/models/app_user.dart';
import '../../data/models/business.dart';
import '../../data/models/place.dart';
import '../../data/repositories/place_repository.dart';
import '../../data/repositories/super_admin_repository.dart';

class SuperAdminViewModel extends ChangeNotifier {
  SuperAdminViewModel({
    required SuperAdminRepository repo,
    required PlaceRepository places,
  })  : _repo = repo,
        _places = places {
    createBusiness = Command1<BusinessCreated, NewBusiness>(_create);
    _placeSub = _places.watchPlaces().listen((p) {
      _all = p;
      _loading = false;
      _error = null;
      notifyListeners();
    }, onError: (_) {
      _loading = false;
      _error = 'Could not load businesses. Check your internet.';
      notifyListeners();
    });
    _adminSub = _repo.watchAdmins().listen((a) {
      _admins = a;
      notifyListeners();
    }, onError: (_) {});
  }

  final SuperAdminRepository _repo;
  final PlaceRepository _places;
  late final Command1<BusinessCreated, NewBusiness> createBusiness;

  StreamSubscription<List<Place>>? _placeSub;
  StreamSubscription<List<AppUser>>? _adminSub;
  List<Place> _all = [];
  List<AppUser> _admins = [];
  bool _loading = true;
  String? _error;

  List<Place> get places => _all;
  bool get loading => _loading;
  String? get error => _error;

  List<AppUser> ownersOf(String placeId) =>
      _admins.where((a) => a.placeIds.contains(placeId)).toList();

  String? _validate(NewBusiness b) {
    if (b.placeName.trim().isEmpty) return 'Enter the business name.';
    if (b.address.trim().isEmpty) return 'Enter the business address.';
    if (!NewBusiness.types.contains(b.type)) return 'Choose a business type.';
    if (b.ownerName.trim().isEmpty) return 'Enter the owner’s name.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(b.ownerEmail.trim())) {
      return 'Enter a valid owner email.';
    }
    if (!b.agreedToTerms) {
      return 'Confirm that the owner agreed to the Terms and Conditions.';
    }
    return null;
  }

  Future<Result<BusinessCreated>> _create(NewBusiness b) async {
    final problem = _validate(b);
    if (problem != null) {
      return Failure<BusinessCreated>(AppException(problem));
    }
    return _repo.createBusiness(b);
  }

  @override
  void dispose() {
    _placeSub?.cancel();
    _adminSub?.cancel();
    createBusiness.dispose();
    super.dispose();
  }
}