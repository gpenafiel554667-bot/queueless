import '../services/connectivity_service.dart';

class ConnectivityRepository {
  ConnectivityRepository(this._service);
  final ConnectivityService _service;

  Stream<bool> watchOnline() async* {
    try {
      yield await _service.isOnline();
    } catch (_) {
      yield true;
    }
    yield* _service.watchOnline().distinct();
  }
}