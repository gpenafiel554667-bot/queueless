// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/app_exception.dart';
import '../../core/command.dart';
import '../../core/result.dart';
import '../../data/models/app_alert.dart';
import '../../data/models/place.dart';
import '../../data/models/ticket.dart';
import '../../data/repositories/place_repository.dart';
import '../../data/repositories/queue_repository.dart';
import '../../domain/queue_rules.dart';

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
  bool _waitingLoaded = false;
  bool _loading = true;
  String? _error;

  // Alerts (BR-11): sent once per ticket and per event.
  final _alerts = StreamController<AppAlert>.broadcast();
  int _alertAhead = 2;
  String? _alertTicketId;
  TicketStatus? _lastStatus;
  bool _sentAlmost = false;

  Stream<AppAlert> get alerts => _alerts.stream;
  int get alertAhead => _alertAhead;
  set alertAhead(int v) {
    _alertAhead = v;
    _checkAlerts();
  }

  Ticket? get ticket => _ticket;
  bool get loading => _loading;
  String? get error => _error;
  String get nowServing => _place?.nowServing ?? '-';

  bool get canLeave =>
      _ticket != null &&
      (_ticket!.status == TicketStatus.waiting ||
          _ticket!.status == TicketStatus.called);

  bool get isFinished => _ticket != null && !canLeave;

  /// Waiting tickets that will be called before mine (see QueueRules).
  int get peopleAhead {
    final t = _ticket;
    if (t == null) return 0;
    return QueueRules.peopleAhead(t, _waiting);
  }

  int get estimatedMinutes => QueueRules.estimatedWaitMinutes(peopleAhead,
      minutesPerPerson:
          _place?.serviceMinutes ?? QueueRules.defaultServiceMinutes);

  void _onTicket(Ticket? t) {
    final oldPlace = _ticket?.placeId;
    _ticket = t;
    _loading = false;
    _error = null;
    if (t == null) {
      _cancelPlaceStreams();
      _place = null;
      _waiting = [];
      _waitingLoaded = false;
    } else if (t.placeId != oldPlace) {
      _cancelPlaceStreams();
      _waiting = [];
      _waitingLoaded = false;
      _watchPlace(t.placeId);
    }
    _checkAlerts();
    notifyListeners();
  }

  void _watchPlace(String placeId) {
    _placeSub = _places.watchPlace(placeId).listen((p) {
      _place = p;
      notifyListeners();
    }, onError: (_) {});
    _waitingSub = _queues.watchWaiting(placeId).listen((l) {
      _waiting = l;
      _waitingLoaded = true;
      _checkAlerts();
      notifyListeners();
    }, onError: (_) {});
  }

  void _cancelPlaceStreams() {
    _placeSub?.cancel();
    _waitingSub?.cancel();
    _placeSub = null;
    _waitingSub = null;
  }

  void _emit(AlertKind kind, String title, String message) {
    if (!_alerts.isClosed) {
      _alerts.add(AppAlert(kind: kind, title: title, message: message));
    }
  }

  void _checkAlerts() {
    final t = _ticket;
    if (t == null) {
      _alertTicketId = null;
      _lastStatus = null;
      return;
    }
    if (t.id != _alertTicketId) {
      _alertTicketId = t.id;
      _sentAlmost = false;
      _lastStatus = null;
    }

    if (_lastStatus != t.status) {
      final first = _lastStatus == null;
      _lastStatus = t.status;
      switch (t.status) {
        case TicketStatus.called:
          _emit(AlertKind.called, 'It is your turn',
              'Please go to the counter at ${t.placeName}.');
        case TicketStatus.done:
          if (!first) {
            _emit(AlertKind.done, 'All done',
                'Thank you for waiting at ${t.placeName}.');
          }
        case TicketStatus.skipped:
          if (!first) {
            _emit(AlertKind.skipped, 'You were skipped',
                'You can join the queue again.');
          }
        case TicketStatus.waiting:
        case TicketStatus.removed:
          break;
      }
    }

    // Wait until the line is loaded, so we never alert on an empty guess.
    if (t.status == TicketStatus.waiting && _waitingLoaded && !_sentAlmost) {
      final ahead = peopleAhead;
      if (ahead <= _alertAhead) {
        _sentAlmost = true;
        _emit(
          AlertKind.almost,
          'Almost your turn',
          ahead == 0
              ? 'You are next. Stay close to the counter.'
              : '$ahead ${ahead == 1 ? 'person is' : 'people are'} ahead of you.',
        );
      }
    }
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
    _alerts.close();
    leave.dispose();
    super.dispose();
  }
}