import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/models/place.dart';
import '../../data/repositories/place_repository.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repo) {
    _repo.seedIfEmpty();
    _sub = _repo.watchPlaces().listen(
      (p) {
        _all = p;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (_) {
        _loading = false;
        _error = 'Could not load places. Check your internet.';
        notifyListeners();
      },
    );
  }

  static const filters = ['All', 'Clinic', 'Barbershop', 'Government'];

  final PlaceRepository _repo;
  StreamSubscription<List<Place>>? _sub;
  List<Place> _all = [];
  bool _loading = true;
  String? _error;
  String _filter = 'All';
  String _query = '';

  bool get loading => _loading;
  String? get error => _error;
  String get filter => _filter;

  List<Place> get places => _all
      .where((p) =>
          (_filter == 'All' || p.type == _filter) &&
          (p.name.toLowerCase().contains(_query) ||
              p.address.toLowerCase().contains(_query)))
      .toList();

  void setFilter(String f) {
    _filter = f;
    notifyListeners();
  }

  void setQuery(String q) {
    _query = q.trim().toLowerCase();
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}