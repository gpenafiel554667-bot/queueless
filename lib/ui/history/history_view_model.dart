import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/models/ticket.dart';
import '../../data/repositories/history_repository.dart';

class HistoryViewModel extends ChangeNotifier {
  HistoryViewModel(HistoryRepository repo) {
    _sub = repo.watchMyHistory().listen(
      (t) {
        _tickets = t;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (_) {
        _loading = false;
        _error = 'Could not load your history. Check your internet.';
        notifyListeners();
      },
    );
  }

  StreamSubscription<List<Ticket>>? _sub;
  List<Ticket> _tickets = [];
  bool _loading = true;
  String? _error;

  List<Ticket> get tickets => _tickets;
  bool get loading => _loading;
  String? get error => _error;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}