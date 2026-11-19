// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/command.dart';
import '../../core/result.dart';
import '../../data/models/app_alert.dart';
import '../../data/repositories/account_repository.dart';
import '../queue/my_queue_view_model.dart';

class AlertsViewModel extends ChangeNotifier {
  AlertsViewModel({
    required MyQueueViewModel queue,
    required AccountRepository account,
    required String uid,
    required int initialAhead,
  })  : _queue = queue,
        _account = account,
        _uid = uid,
        _ahead = initialAhead {
    setAhead = Command1<void, int>(_setAhead);
    _sub = _queue.alerts.listen((a) {
      _items.insert(0, a);
      _fresh.add(a);
      notifyListeners();
    });
    _queue.alertAhead = _ahead;
  }

  final MyQueueViewModel _queue;
  final AccountRepository _account;
  final String _uid;
  late final Command1<void, int> setAhead;
  final _fresh = StreamController<AppAlert>.broadcast();
  final List<AppAlert> _items = [];
  StreamSubscription<AppAlert>? _sub;
  int _ahead;

  int get ahead => _ahead;
  List<AppAlert> get items => List.unmodifiable(_items);

  /// New alerts, used by the shell to show a message on screen.
  Stream<AppAlert> get fresh => _fresh.stream;

  Future<Result<void>> _setAhead(int v) async {
    final old = _ahead;
    _ahead = v;
    _queue.alertAhead = v;
    notifyListeners();
    final r = await _account.setAlertAhead(_uid, v);
    if (r is Failure<void>) {
      _ahead = old;
      _queue.alertAhead = old;
      notifyListeners();
    }
    return r;
  }

  @override
  void dispose() {
    _sub?.cancel();
    _fresh.close();
    setAhead.dispose();
    super.dispose();
  }
}