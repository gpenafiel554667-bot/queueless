import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  ConnectivityService({Connectivity? plugin})
      : _plugin = plugin ?? Connectivity();

  final Connectivity _plugin;

  bool _online(List<ConnectivityResult> r) =>
      r.isNotEmpty && !r.every((x) => x == ConnectivityResult.none);

  Future<bool> isOnline() async => _online(await _plugin.checkConnectivity());

  Stream<bool> watchOnline() => _plugin.onConnectivityChanged.map(_online);
}