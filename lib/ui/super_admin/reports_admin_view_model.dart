import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/command.dart';
import '../../data/models/report.dart';
import '../../data/repositories/report_repository.dart';

class ReportsAdminViewModel extends ChangeNotifier {
  ReportsAdminViewModel(ReportRepository repo) {
    setStatus = Command1<void, (String, ReportStatus)>(
        (a) => repo.setStatus(a.$1, a.$2));
    _reportSub = repo.watchAllReports().listen((r) {
      _reports = r;
      _loading = false;
      _error = null;
      notifyListeners();
    }, onError: (_) {
      _loading = false;
      _error = 'Could not load reports. Check your internet.';
      notifyListeners();
    });
    _feedbackSub = repo.watchFeedback().listen((f) {
      _feedback = f;
      notifyListeners();
    }, onError: (_) {});
  }

  late final Command1<void, (String, ReportStatus)> setStatus;
  StreamSubscription<List<Report>>? _reportSub;
  StreamSubscription<List<FeedbackEntry>>? _feedbackSub;
  List<Report> _reports = [];
  List<FeedbackEntry> _feedback = [];
  bool _loading = true;
  String? _error;

  List<Report> get reports => _reports;
  List<FeedbackEntry> get feedback => _feedback;
  bool get loading => _loading;
  String? get error => _error;

  int get openCount =>
      _reports.where((r) => r.status != ReportStatus.fixed).length;

  double? get averageRating {
    final rated = _feedback.where((f) => f.rating >= 1).toList();
    if (rated.isEmpty) return null;
    return rated.fold<int>(0, (s, f) => s + f.rating) / rated.length;
  }

  @override
  void dispose() {
    _reportSub?.cancel();
    _feedbackSub?.cancel();
    setStatus.dispose();
    super.dispose();  
  }
}