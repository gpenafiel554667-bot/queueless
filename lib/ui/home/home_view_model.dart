import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/models/place.dart';
import '../../data/repositories/place_repository.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repo) {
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

  final PlaceRepository _repo;
  StreamSubscription<List<Place>>? _sub;
  List<Place> _all = [];
  bool _loading = true;
  String? _error;
  String _filter = 'All';
  String _query = '';

  bool get loading => _loading;
  String? get error => _error;

  /// All, then every business type that exists (any kind, no duplicates).
  List<String> get filters {
    final seen = <String>{};
    final types = <String>[];
    for (final p in _all) {
      final t = p.type.trim();
      if (t.isEmpty) continue;
      if (seen.add(t.toLowerCase())) types.add(t);
    }
    types.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return ['All', ...types];
  }

  /// The selected filter, or All if no place of that type exists anymore.
  String get filter {
    if (_filter == 'All') return 'All';
    for (final f in filters) {
      if (f.toLowerCase() == _filter.toLowerCase()) return f;
    }
    return 'All';
  }

  List<Place> get places {
    final f = filter.toLowerCase();
    return _all
        .where((p) =>
            (f == 'all' || p.type.toLowerCase() == f) &&
            (p.name.toLowerCase().contains(_query) ||
                p.address.toLowerCase().contains(_query)))
        .toList();
  }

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