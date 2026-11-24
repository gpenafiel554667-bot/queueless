import 'package:flutter/foundation.dart';
import '../../core/app_exception.dart';
import '../../core/command.dart';
import '../../core/result.dart';
import '../../data/models/app_user.dart';
import '../../data/models/report.dart';
import '../../data/repositories/report_repository.dart';

class ReportViewModel extends ChangeNotifier {
  ReportViewModel(this._repo, this._role) {
    send = Command1<void, (ReportCategory, String)>(_send);
  }

  final ReportRepository _repo;
  final UserRole _role;
  late final Command1<void, (ReportCategory, String)> send;

  Future<Result<void>> _send((ReportCategory, String) args) async {
    final (category, message) = args;
    final text = message.trim();
    if (text.length < 5) {
      return const Failure<void>(AppException(
          'Please describe the problem (at least 5 characters).'));
    }
    if (text.length > 1000) {
      return const Failure<void>(
          AppException('Please keep it under 1000 characters.'));
    }
    return _repo.sendReport(category, text, _role);
  }

  @override
  void dispose() {
    send.dispose();
    super.dispose();
  }
}