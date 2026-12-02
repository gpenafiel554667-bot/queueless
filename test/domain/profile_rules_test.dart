import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/domain/profile_rules.dart';

void main() {
  group('ProfileRules.validateNickname', () {
    test('accepts a trimmed nickname within the limit', () {
      expect(ProfileRules.validateNickname('  Renan  '), isNull);
    });

    test('rejects a blank nickname', () {
      expect(ProfileRules.validateNickname('   '), 'Enter a nickname.');
    });

    test('rejects a nickname longer than 40 characters', () {
      expect(
        ProfileRules.validateNickname('a' * 41),
        'Use 40 characters or fewer.',
      );
    });
  });
}
