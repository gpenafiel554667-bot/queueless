import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/command.dart';
import '../../data/models/place.dart';
import '../../data/models/ticket.dart';
import '../../data/repositories/place_repository.dart';
import '../../data/repositories/queue_repository.dart';

class PlaceDetailsViewModel extends ChangeNotifier {
  PlaceDetailsViewModel({
    required PlaceRepository places,
    required this._queues,
    required this.placeId,
  }) {
    join = Command0<Ticket>(
      () => _queues.joinQueue(
        placeId,
        priority: _priority && (_place?.priorityEnabled ?? true),
      ),
    );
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
  final QueueRepository _queues;
  StreamSubscription<Place?>? _sub;
  late final Command0<Ticket> join;
  Place? _place;
  bool _loading = true;
  String? _error;
  bool _priority = false;

  Place? get place => _place;
  bool get loading => _loading;
  String? get error => _error;
  bool get priority => _priority;

  void setPriority(bool v) {
    _priority = v;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    join.dispose();
    super.dispose();
  }
}
