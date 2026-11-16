class NewBusiness {
  const NewBusiness({
    required this.placeName,
    required this.address,
    required this.type,
    required this.ownerName,
    required this.ownerEmail,
    required this.agreedToTerms,
  });

  static const types = ['Clinic', 'Barbershop', 'Government'];

  final String placeName, address, type, ownerName, ownerEmail;
  final bool agreedToTerms;
}

class BusinessCreated {
  const BusinessCreated({
    required this.placeName,
    required this.ownerEmail,
    required this.tempPassword,
    required this.emailSent,
  });

  final String placeName, ownerEmail, tempPassword;
  final bool emailSent;
}