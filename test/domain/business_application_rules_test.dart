import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/domain/business_application_rules.dart';

String? check({
  String ownerName = 'Juan Dela Cruz',
  String contactNumber = '0917 123 4567',
  String placeName = 'Davao Dental Clinic',
  String address = 'J.P. Laurel Ave, Bajada, Davao City',
  String type = 'Clinic',
  String publicPage = '',
  bool agreedToTerms = true,
}) => BusinessApplicationRules.validate(
  ownerName: ownerName,
  contactNumber: contactNumber,
  placeName: placeName,
  address: address,
  type: type,
  publicPage: publicPage,
  agreedToTerms: agreedToTerms,
);

void main() {
  test('accepts a complete application', () {
    expect(check(), isNull);
    expect(check(publicPage: 'https://facebook.com/davaodental'), isNull);
  });

  test('requires the owner name', () {
    expect(check(ownerName: ' '), isNotNull);
  });

  test('requires a real-looking contact number', () {
    expect(check(contactNumber: '123'), isNotNull);
    expect(check(contactNumber: '1' * 16), isNotNull);
  });

  test('requires the business name and full address', () {
    expect(check(placeName: 'A'), isNotNull);
    expect(check(address: 'Abc'), isNotNull);
  });

  test('rejects an invalid business type', () {
    expect(check(type: ''), isNotNull);
  });

  test('public page must be an https link', () {
    expect(check(publicPage: 'http://example.com'), isNotNull);
    expect(check(publicPage: 'not a link'), isNotNull);
  });

  test('requires accepting the terms', () {
    expect(check(agreedToTerms: false), isNotNull);
  });
}
