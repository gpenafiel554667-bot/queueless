import 'package:flutter/foundation.dart';
import '../../core/app_exception.dart';
import '../../core/command.dart';
import '../../core/result.dart';
import '../../data/repositories/account_repository.dart';

class ForgotPasswordViewModel extends ChangeNotifier {
  ForgotPasswordViewModel(this._repo) {
    send = Command1<void, String>(_send);
  }

  final AccountRepository _repo;
  late final Command1<void, String> send;

  Future<Result<void>> _send(String email) async {
    final e = email.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      return const Failure<void>(AppException('Enter a valid email.'));
    }
    return _repo.sendPasswordReset(e);
  }

  @override
  void dispose() {
    send.dispose();
    super.dispose();
  }
}