import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/repositories/connectivity_repository.dart';

class ConnectivityViewModel extends ChangeNotifier {
  ConnectivityViewModel(this._repo) {
    _sub = _repo.watchOnline().listen((o) {
      _online = o;
      notifyListeners();
    }, onError: (_) {});
  }

  final ConnectivityRepository _repo;
  StreamSubscription<bool>? _sub;
  bool _online = true;

  bool get online => _online;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}