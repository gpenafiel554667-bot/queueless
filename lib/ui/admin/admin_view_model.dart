// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/app_exception.dart';
import '../../core/command.dart';
import '../../core/result.dart';
import '../../data/models/place.dart';
import '../../data/models/place_settings.dart';
import '../../data/models/ticket.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/place_repository.dart';
import '../../domain/queue_rules.dart';

class AdminViewModel extends ChangeNotifier {
  AdminViewModel({
    required AdminRepository admin,
    required PlaceRepository places,
    required List<String> allowedPlaceIds,
    DateTime Function()? clock,
  })  : _admin = admin,
        _places = places,
        _allowed = allowedPlaceIds,
        _clock = clock ?? DateTime.now {
    callNext = Command0<void>(_callNext);
    finishCurrent = Command0<void>(() => _closeCurrent(TicketStatus.done));
    skipCurrent = Command0<void>(() => _closeCurrent(TicketStatus.skipped));
    removeCurrent = Command0<void>(() => _closeCurrent(TicketStatus.removed));
    removeTicket = Command1<void, Ticket>((t) {
      final id = _selectedId;
      if (id == null) {
        return Future.value(
            const Failure<void>(AppException('No place selected.')));
      }
      return _admin.close(id, t.id, TicketStatus.removed);
    });
    setOpen = Command1<void, bool>(_setOpen);
    saveSettings = Command1<void, PlaceSettings>(_saveSettings);
    closeDay = Command0<void>(_closeDay);

    // Refresh the "called X min ago" text while a ticket is being served.
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (current?.calledAt != null) notifyListeners();
    });

    _listSub = _places.watchPlaces().listen(
      (all) {
        final list = all.where((p) => _allowed.contains(p.id)).toList();
        _allPlaces = list;
        _loading = false;
        _error = null;
        if (_selectedId == null && list.isNotEmpty) {
          select(list.first.id);
        } else {
          notifyListeners();
        }
      },
      onError: (_) {
        _loading = false;
        _error = 'Could not load places. Check your internet.';
        notifyListeners();
      },
    );
  }

  final AdminRepository _admin;
  final PlaceRepository _places;
  final List<String> _allowed;
  final DateTime Function() _clock;

  late final Command0<void> callNext;
  late final Command0<void> finishCurrent;
  late final Command0<void> skipCurrent;
  late final Command0<void> removeCurrent;
  late final Command1<void, Ticket> removeTicket;
  late final Command1<void, bool> setOpen;
  late final Command1<void, PlaceSettings> saveSettings;
  late final Command0<void> closeDay;

  Timer? _timer;
  StreamSubscription<List<Place>>? _listSub;
  StreamSubscription<Place?>? _placeSub;
  StreamSubscription<List<Ticket>>? _ticketSub;

  List<Place> _allPlaces = [];
  String? _selectedId;
  Place? _place;
  List<Ticket> _tickets = [];
  bool _loading = true;
  String? _error;

  List<Place> get places => _allPlaces;
  String? get selectedId => _selectedId;
  Place? get place => _place;
  bool get loading => _loading;
  String? get error => _error;
  bool get suspended => _place?.suspended ?? false;

  /// The ticket being served now (status called), if any.
  Ticket? get current {
    for (final t in _tickets) {
      if (t.status == TicketStatus.called) return t;
    }
    return null;
  }

  /// Minutes since the current ticket was called, or null if unknown.
  int? get calledMinutes {
    final at = current?.calledAt;
    if (at == null) return null;
    return QueueRules.minutesBetween(at, _clock());
  }

  /// The called customer may not be here (see QueueRules.noShowMinutes).
  bool get noShowSuspected => QueueRules.isNoShow(calledMinutes);

  /// Waiting tickets in calling order (see QueueRules).
  List<Ticket> get waiting => QueueRules.sortWaiting(
      _tickets.where((t) => t.status == TicketStatus.waiting));

  Ticket? get next {
    final w = waiting;
    return w.isEmpty ? null : w.first;
  }

  int get waitingCount => waiting.length;
  int get totalToday => _place?.totalToday ?? 0;
  bool get isEmptyQueue => _tickets.isEmpty;
  bool get canCallNext => !suspended && current == null && next != null;

  void select(String id) {
    _placeSub?.cancel();
    _ticketSub?.cancel();
    _selectedId = id;
    _place = null;
    _tickets = [];
    _placeSub = _places.watchPlace(id).listen((p) {
      _place = p;
      notifyListeners();
    }, onError: (_) {});
    _ticketSub = _admin.watchActive(id).listen((l) {
      _tickets = l;
      notifyListeners();
    }, onError: (_) {
      _error = 'Could not load the queue. Check your internet.';
      notifyListeners();
    });
    notifyListeners();
  }

  Future<Result<void>> _callNext() async {
    final id = _selectedId;
    final n = next;
    if (id == null || n == null) {
      return const Failure<void>(AppException('No one is waiting.'));
    }
    if (suspended) {
      return const Failure<void>(AppException(
          'This business is suspended. Contact the QueueLess developer.'));
    }
    if (current != null) {
      return const Failure<void>(
          AppException('Finish the current ticket first.'));
    }
    return _admin.call(id, n.id);
  }

  Future<Result<void>> _closeCurrent(TicketStatus status) async {
    final id = _selectedId;
    final c = current;
    if (id == null || c == null) {
      return const Failure<void>(
          AppException('There is no ticket being served.'));
    }
    return _admin.close(id, c.id, status);
  }

  Future<Result<void>> _setOpen(bool open) async {
    final id = _selectedId;
    if (id == null) {
      return const Failure<void>(AppException('No place selected.'));
    }
    return _admin.setOpen(id, open);
  }

  Future<Result<void>> _saveSettings(PlaceSettings s) async {
    final id = _selectedId;
    if (id == null) {
      return const Failure<void>(AppException('No place selected.'));
    }
    final problem = QueueRules.validateSettings(
        serviceMinutes: s.serviceMinutes, maxQueue: s.maxQueue);
    if (problem != null) return Failure<void>(AppException(problem));
    return _admin.saveSettings(id, s);
  }

  Future<Result<void>> _closeDay() async {
    final id = _selectedId;
    if (id == null) {
      return const Failure<void>(AppException('No place selected.'));
    }
    return _admin.closeDay(id);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _listSub?.cancel();
    _placeSub?.cancel();
    _ticketSub?.cancel();
    callNext.dispose();
    finishCurrent.dispose();
    skipCurrent.dispose();
    removeCurrent.dispose();
    removeTicket.dispose();
    setOpen.dispose();
    saveSettings.dispose();
    closeDay.dispose();
    super.dispose();
  }
}