import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/data/models/app_user.dart';

void main() {
  group('AppUser guest fields', () {
    test('reads anonymous status and active ticket', () {
      final user = AppUser.fromMap('guest-1', {
        'email': '',
        'displayName': '',
        'role': 'user',
        'isAnonymous': true,
        'activeTicketId': 'ticket-1',
      });

      expect(user.isAnonymous, isTrue);
      expect(user.activeTicketId, 'ticket-1');
      expect(user.role, UserRole.user);
    });

    test('defaults to a permanent user without an active ticket', () {
      final user = AppUser.fromMap('account-1', {
        'email': 'customer@example.com',
        'displayName': 'Customer',
        'role': 'user',
      });

      expect(user.isAnonymous, isFalse);
      expect(user.activeTicketId, isNull);
    });
  });
}
