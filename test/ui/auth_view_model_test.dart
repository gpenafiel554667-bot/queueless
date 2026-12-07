import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/core/result.dart';
import 'package:queueless/data/models/app_user.dart';
import 'package:queueless/data/repositories/auth_repository.dart';
import 'package:queueless/ui/auth/auth_view_model.dart';

class FakeAuthRepository implements AuthRepository {
  final users = StreamController<AppUser?>.broadcast();
  bool signedOut = false;

  @override
  Stream<AppUser?> watchUser() => users.stream;

  @override
  Future<Result<void>> signIn(String email, String password) async =>
      const Ok<void>(null);

  @override
  Future<Result<void>> signInAnonymously() async => const Ok<void>(null);

  @override
  Future<Result<void>> signUp(
    String name,
    String email,
    String password,
  ) async => const Ok<void>(null);

  @override
  Future<void> signOut() async {
    signedOut = true;
    users.add(null);
  }
}

void main() {
  test('sign out clears the active user', () async {
    final repository = FakeAuthRepository();
    final viewModel = AuthViewModel(repository);
    repository.users.add(
      const AppUser(
        uid: 'customer-1',
        email: 'customer@example.com',
        displayName: 'Customer',
        role: UserRole.user,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.user?.uid, 'customer-1');

    await viewModel.signOut();

    expect(repository.signedOut, isTrue);
    expect(viewModel.user, isNull);
    expect(viewModel.ready, isTrue);

    viewModel.dispose();
    await repository.users.close();
  });
}
