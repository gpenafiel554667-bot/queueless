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

/// Another place for an owner who already has an account.
class NewPlaceForOwner {
  const NewPlaceForOwner({
    required this.ownerUid,
    required this.name,
    required this.address,
    required this.type,
  });

  final String ownerUid, name, address, type;
}

class PlaceEdit {
  const PlaceEdit({
    required this.placeId,
    required this.name,
    required this.address,
    required this.type,
  });

  final String placeId, name, address, type;
}