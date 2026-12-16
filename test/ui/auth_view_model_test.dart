import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/core/result.dart';
import 'package:queueless/data/models/app_user.dart';
import 'package:queueless/data/repositories/auth_repository.dart';
import 'package:queueless/data/repositories/push_notification_repository.dart';
import 'package:queueless/ui/auth/auth_view_model.dart';

class FakePushRepository implements PushNotificationRepository {
  int enabled = 0;
  int detached = 0;

  @override
  Future<Result<void>> enable() async {
    enabled++;
    return const Ok<void>(null);
  }

  @override
  Future<void> detach() async => detached++;

  @override
  Future<Result<void>> disable() async => const Ok<void>(null);
}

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

  test('registers push once per login and detaches it on sign out', () async {
    final repository = FakeAuthRepository();
    final push = FakePushRepository();
    final viewModel = AuthViewModel(repository, push: push);
    const user = AppUser(
      uid: 'customer-1',
      email: 'customer@example.com',
      displayName: 'Customer',
      role: UserRole.user,
    );
    repository.users.add(user);
    repository.users.add(user); // profile updates must not re-register
    await Future<void>.delayed(Duration.zero);

    expect(push.enabled, 1);

    await viewModel.signOut();
    expect(push.detached, 1);

    repository.users.add(user);
    await Future<void>.delayed(Duration.zero);
    expect(push.enabled, 2);

    viewModel.dispose();
    await repository.users.close();
  });
}
