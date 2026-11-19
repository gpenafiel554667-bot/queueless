import 'package:flutter/foundation.dart';
import '../../core/app_exception.dart';
import '../../core/command.dart';
import '../../core/result.dart';
import '../../data/repositories/account_repository.dart';

class DeleteAccountViewModel extends ChangeNotifier {
  DeleteAccountViewModel(this._repo) {
    delete = Command1<void, (String, String)>(_delete);
  }

  final AccountRepository _repo;
  late final Command1<void, (String, String)> delete;

  /// args: (password, confirmation text)
  Future<Result<void>> _delete((String, String) args) async {
    final (password, confirm) = args;
    if (confirm.trim() != 'DELETE') {
      return const Failure<void>(AppException('Type DELETE to confirm.'));
    }
    if (password.isEmpty) {
      return const Failure<void>(AppException('Enter your password.'));
    }
    return _repo.deleteAccount(password);
  }

  @override
  void dispose() {
    delete.dispose();
    super.dispose();
  }
}