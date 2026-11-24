import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/models/report.dart';
import '../../data/repositories/report_repository.dart';

class MyReportsViewModel extends ChangeNotifier {
  MyReportsViewModel(ReportRepository repo) {
    _sub = repo.watchMyReports().listen(
      (r) {
        _reports = r;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (_) {
        _loading = false;
        _error = 'Could not load your reports. Check your internet.';
        notifyListeners();
      },
    );
  }

  StreamSubscription<List<Report>>? _sub;
  List<Report> _reports = [];
  bool _loading = true;
  String? _error;

  List<Report> get reports => _reports;
  bool get loading => _loading;
  String? get error => _error;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}