import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/domain/business_types.dart';

void main() {
  group('normalize', () {
    test('matches a suggestion ignoring case and spaces', () {
      expect(BusinessTypes.normalize('  clinic '), 'Clinic');
      expect(BusinessTypes.normalize('BARBERSHOP'), 'Barbershop');
    });

    test('capitalizes each word of a custom type and cleans spaces', () {
      expect(BusinessTypes.normalize('pharmacy'), 'Pharmacy');
      expect(BusinessTypes.normalize('  dental   clinic center '),
          'Dental Clinic Center');
      expect(BusinessTypes.normalize('ICT center'), 'ICT Center');
    });
  });

  group('validate', () {
    test('accepts common and custom types', () {
      expect(BusinessTypes.validate('Clinic'), isNull);
      expect(BusinessTypes.validate('pharmacy'), isNull);
      expect(BusinessTypes.validate('Milk Tea & Snacks'), isNull);
      expect(BusinessTypes.validate('Café'), isNull);
    });

    test('rejects an empty type', () {
      expect(BusinessTypes.validate(''), isNotNull);
      expect(BusinessTypes.validate('   '), isNotNull);
    });

    test('rejects a type that is too long', () {
      expect(BusinessTypes.validate('x' * 31), isNotNull);
    });

    test('rejects strange characters', () {
      expect(BusinessTypes.validate('Shop <b>'), isNotNull);
    });

    test('rejects the word All, which the filter already uses', () {
      expect(BusinessTypes.validate('all'), isNotNull);
    });
  });

  test('knows which types are suggestions', () {
    expect(BusinessTypes.isSuggestion('clinic'), isTrue);
    expect(BusinessTypes.isSuggestion('Pharmacy'), isFalse);
  });
}