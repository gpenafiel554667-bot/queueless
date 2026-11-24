import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/core/result.dart';
import 'package:queueless/data/models/app_user.dart';
import 'package:queueless/data/models/report.dart';
import 'package:queueless/data/repositories/report_repository.dart';
import 'package:queueless/ui/support/feedback_view_model.dart';
import 'package:queueless/ui/support/report_view_model.dart';

class FakeReportRepository implements ReportRepository {
  int reports = 0, feedbacks = 0;
  ReportCategory? category;
  String? message;
  UserRole? role;
  int? rating;

  @override
  Future<Result<void>> sendReport(
      ReportCategory c, String m, UserRole r) async {
    reports++;
    category = c;
    message = m;
    role = r;
    return const Ok<void>(null);
  }

  @override
  Future<Result<void>> sendFeedback(int rt, String m, UserRole r) async {
    feedbacks++;
    rating = rt;
    message = m;
    role = r;
    return const Ok<void>(null);
  }

  @override
  Future<Result<void>> setStatus(String reportId, ReportStatus status) async =>
      const Ok<void>(null);

  @override
  Stream<List<Report>> watchMyReports() => const Stream.empty();

  @override
  Stream<List<Report>> watchAllReports() => const Stream.empty();

  @override
  Stream<List<FeedbackEntry>> watchFeedback() => const Stream.empty();
}

void main() {
  group('ReportViewModel', () {
    late FakeReportRepository repo;
    late ReportViewModel vm;

    setUp(() {
      repo = FakeReportRepository();
      vm = ReportViewModel(repo, UserRole.user);
    });

    tearDown(() => vm.dispose());

    test('rejects a message that is too short', () async {
      await vm.send.execute((ReportCategory.other, ' abc '));
      expect(vm.send.hasError, isTrue);
      expect(repo.reports, 0);
    });

    test('rejects a message that is too long', () async {
      await vm.send.execute((ReportCategory.other, 'x' * 1001));
      expect(vm.send.hasError, isTrue);
      expect(repo.reports, 0);
    });

    test('sends a clean report with the category and role', () async {
      await vm.send.execute((ReportCategory.noAlert, '  No alert came.  '));
      expect(vm.send.completed, isTrue);
      expect(repo.category, ReportCategory.noAlert);
      expect(repo.message, 'No alert came.');
      expect(repo.role, UserRole.user);
    });
  });

  group('FeedbackViewModel', () {
    late FakeReportRepository repo;
    late FeedbackViewModel vm;

    setUp(() {
      repo = FakeReportRepository();
      vm = FeedbackViewModel(repo, UserRole.admin);
    });

    tearDown(() => vm.dispose());

    test('needs a rating from 1 to 5', () async {
      await vm.send.execute((0, 'hello'));
      expect(vm.send.hasError, isTrue);
      await vm.send.execute((6, 'hello'));
      expect(vm.send.hasError, isTrue);
      expect(repo.feedbacks, 0);
    });

    test('the message is optional', () async {
      await vm.send.execute((4, '   '));
      expect(vm.send.completed, isTrue);
      expect(repo.rating, 4);
      expect(repo.message, '');
      expect(repo.role, UserRole.admin);
    });
  });

  group('report codes', () {
    test('categories and statuses round trip', () {
      for (final c in ReportCategory.values) {
        expect(ReportCategory.fromCode(c.code), c);
      }
      for (final s in ReportStatus.values) {
        expect(ReportStatus.fromCode(s.code), s);
      }
    });

    test('unknown codes fall back safely', () {
      expect(ReportCategory.fromCode('weird'), ReportCategory.other);
      expect(ReportStatus.fromCode(null), ReportStatus.sent);
    });
  });
}