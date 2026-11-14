import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/app_exception.dart';
import '../../core/command.dart';
import '../../core/result.dart';
import '../../data/models/place.dart';
import '../../data/models/ticket.dart';
import '../../data/repositories/place_repository.dart';
import '../../data/repositories/queue_repository.dart';

class MyQueueViewModel extends ChangeNotifier {
  MyQueueViewModel({
    required QueueRepository queues,
    required PlaceRepository places,
  })  : _queues = queues,
        _places = places {
    leave = Command0<void>(_leave);
    _ticketSub = _queues.watchMyActiveTicket().listen(
      _onTicket,
      onError: (_) {
        _loading = false;
        _error = 'Could not load your queue. Check your internet.';
        notifyListeners();
      },
    );
  }

  final QueueRepository _queues;
  final PlaceRepository _places;
  late final Command0<void> leave;

  StreamSubscription<Ticket?>? _ticketSub;
  StreamSubscription<Place?>? _placeSub;
  StreamSubscription<List<Ticket>>? _waitingSub;

  Ticket? _ticket;
  Place? _place;
  List<Ticket> _waiting = [];
  bool _loading = true;
  String? _error;

  Ticket? get ticket => _ticket;
  bool get loading => _loading;
  String? get error => _error;
  String get nowServing => _place?.nowServing ?? '-';

  bool get canLeave =>
      _ticket != null &&
      (_ticket!.status == TicketStatus.waiting ||
          _ticket!.status == TicketStatus.called);

  bool get isFinished => _ticket != null && !canLeave;

  /// Waiting tickets of the same place with a smaller number than mine.
  int get peopleAhead {
    final t = _ticket;
    if (t == null || t.status != TicketStatus.waiting) return 0;
    return _waiting.where((w) => w.id != t.id && _before(w, t)).length;
  }

  /// Same order the admin uses: priority first, then ticket number.
  bool _before(Ticket a, Ticket b) =>
      a.priority != b.priority ? a.priority : a.seq < b.seq;

  void _onTicket(Ticket? t) {
    final oldPlace = _ticket?.placeId;
    _ticket = t;
    _loading = false;
    _error = null;
    if (t == null) {
      _cancelPlaceStreams();
      _place = null;
      _waiting = [];
    } else if (t.placeId != oldPlace) {
      _cancelPlaceStreams();
      _watchPlace(t.placeId);
    }
    notifyListeners();
  }

  void _watchPlace(String placeId) {
    _placeSub = _places.watchPlace(placeId).listen((p) {
      _place = p;
      notifyListeners();
    }, onError: (_) {});
    _waitingSub = _queues.watchWaiting(placeId).listen((l) {
      _waiting = l;
      notifyListeners();
    }, onError: (_) {});
  }

  void _cancelPlaceStreams() {
    _placeSub?.cancel();
    _waitingSub?.cancel();
    _placeSub = null;
    _waitingSub = null;
  }

  Future<Result<void>> _leave() async {
    final t = _ticket;
    if (t == null) {
      return const Failure<void>(AppException('No active ticket.'));
    }
    return _queues.leaveQueue(t.id);
  }

  Future<void> dismissFinished() => _queues.clearActive();

  @override
  void dispose() {
    _ticketSub?.cancel();
    _cancelPlaceStreams();
    leave.dispose();
    super.dispose();
  }
}