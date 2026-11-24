import 'package:flutter/foundation.dart';
import '../../core/app_exception.dart';
import '../../core/command.dart';
import '../../core/result.dart';
import '../../data/models/app_user.dart';
import '../../data/repositories/report_repository.dart';

class FeedbackViewModel extends ChangeNotifier {
  FeedbackViewModel(this._repo, this._role) {
    send = Command1<void, (int, String)>(_send);
  }

  final ReportRepository _repo;
  final UserRole _role;
  late final Command1<void, (int, String)> send;

  Future<Result<void>> _send((int, String) args) async {
    final (rating, message) = args;
    if (rating < 1 || rating > 5) {
      return const Failure<void>(
          AppException('Please choose a rating from 1 to 5 stars.'));
    }
    final text = message.trim();
    if (text.length > 1000) {
      return const Failure<void>(
          AppException('Please keep it under 1000 characters.'));
    }
    return _repo.sendFeedback(rating, text, _role);
  }

  @override
  void dispose() {
    send.dispose();
    super.dispose();
  }
}