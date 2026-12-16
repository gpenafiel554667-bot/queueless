import 'business_types.dart';

class BusinessApplicationRules {
  const BusinessApplicationRules._();

  static String? validate({
    required String ownerName,
    required String contactNumber,
    required String placeName,
    required String address,
    required String type,
    required String publicPage,
    required bool agreedToTerms,
  }) {
    if (ownerName.trim().length < 2 || ownerName.trim().length > 80) {
      return 'Enter the owner’s full name (2–80 characters).';
    }
    final digits = contactNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Enter a valid business contact number.';
    }
    if (placeName.trim().length < 2 || placeName.trim().length > 100) {
      return 'Enter a business name (2–100 characters).';
    }
    if (address.trim().length < 5 || address.trim().length > 200) {
      return 'Enter the full business address in Davao City.';
    }
    final typeError = BusinessTypes.validate(type);
    if (typeError != null) return typeError;
    final page = publicPage.trim();
    if (page.isNotEmpty &&
        (page.length > 300 ||
            Uri.tryParse(page)?.scheme != 'https' ||
            Uri.tryParse(page)?.host.isEmpty != false)) {
      return 'Use a valid public page link that starts with https://.';
    }
    if (!agreedToTerms) {
      return 'Please accept the business terms before submitting.';
    }
    return null;
  }
}
