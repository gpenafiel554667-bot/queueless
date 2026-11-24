import '../../core/app_exception.dart';
import '../../core/result.dart';
import '../models/app_user.dart';
import '../models/report.dart';
import '../services/report_service.dart';

class ReportRepository {
  ReportRepository(this._service);
  final ReportService _service;

  String _roleCode(UserRole r) => switch (r) {
        UserRole.user => 'user',
        UserRole.admin => 'admin',
        UserRole.superAdmin => 'superadmin',
      };

  Future<Result<void>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Ok<void>(null);
    } on AppException catch (e) {
      return Failure<void>(e);
    } catch (_) {
      return const Failure<void>(AppException(
          'Something went wrong. Check your internet and try again.'));
    }
  }

  Future<Result<void>> sendReport(
          ReportCategory category, String message, UserRole role) =>
      _guard(() => _service.sendReport(
          category: category.code, message: message, role: _roleCode(role)));

  Future<Result<void>> sendFeedback(
          int rating, String message, UserRole role) =>
      _guard(() => _service.sendFeedback(
          rating: rating, message: message, role: _roleCode(role)));

  Future<Result<void>> setStatus(String reportId, ReportStatus status) =>
      _guard(() => _service.setStatus(reportId, status.code));

  Stream<List<Report>> watchMyReports() =>
      _service.watchMyReports().map((l) {
        final r = l.map(Report.fromMap).toList();
        r.sort(_newestFirst);
        return r;
      });

  Stream<List<Report>> watchAllReports() => _service
      .watchAllReports()
      .map((l) => l.map(Report.fromMap).toList());

  Stream<List<FeedbackEntry>> watchFeedback() => _service
      .watchFeedback()
      .map((l) => l.map(FeedbackEntry.fromMap).toList());

  static int _newestFirst(Report a, Report b) {
    final x = a.createdAt, y = b.createdAt;
    if (x == null && y == null) return 0;
    if (x == null) return -1;
    if (y == null) return 1;
    return y.compareTo(x);
  }
}