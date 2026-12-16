enum BusinessApplicationStatus { pending, approved, rejected }

class BusinessApplication {
  const BusinessApplication({
    required this.uid,
    required this.ownerName,
    required this.ownerEmail,
    required this.contactNumber,
    required this.placeName,
    required this.address,
    required this.type,
    required this.publicPage,
    required this.status,
    this.reviewNote = '',
  });

  final String uid;
  final String ownerName;
  final String ownerEmail;
  final String contactNumber;
  final String placeName;
  final String address;
  final String type;
  final String publicPage;
  final BusinessApplicationStatus status;
  final String reviewNote;

  factory BusinessApplication.fromMap(String uid, Map<String, dynamic> map) =>
      BusinessApplication(
        uid: uid,
        ownerName: (map['ownerName'] ?? '') as String,
        ownerEmail: (map['ownerEmail'] ?? '') as String,
        contactNumber: (map['contactNumber'] ?? '') as String,
        placeName: (map['placeName'] ?? '') as String,
        address: (map['address'] ?? '') as String,
        type: (map['type'] ?? '') as String,
        publicPage: (map['publicPage'] ?? '') as String,
        status: BusinessApplicationStatus.values.firstWhere(
          (status) => status.name == map['status'],
          orElse: () => BusinessApplicationStatus.pending,
        ),
        reviewNote: (map['reviewNote'] ?? '') as String,
      );
}

class NewBusinessApplication {
  const NewBusinessApplication({
    required this.ownerName,
    required this.contactNumber,
    required this.placeName,
    required this.address,
    required this.type,
    required this.publicPage,
    required this.agreedToTerms,
  });

  final String ownerName;
  final String contactNumber;
  final String placeName;
  final String address;
  final String type;
  final String publicPage;
  final bool agreedToTerms;
}
