enum UserRole { user, admin, superAdmin }

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.placeIds = const [],
    this.alertAhead = 2,
    this.profilePhotoUrl,
    this.isAnonymous = false,
    this.activeTicketId,
    this.businessApplicationStatus,
  });

  final String uid, email, displayName;
  final UserRole role;
  final List<String> placeIds;
  final String? profilePhotoUrl;
  final bool isAnonymous;
  final String? activeTicketId;
  final String? businessApplicationStatus;

  /// Alert me when this many people (or fewer) are ahead of me.
  final int alertAhead;

  factory AppUser.fromMap(String uid, Map<String, dynamic> m) => AppUser(
    uid: uid,
    email: (m['email'] ?? '') as String,
    displayName: (m['displayName'] ?? '') as String,
    role: switch (m['role']) {
      'superadmin' => UserRole.superAdmin,
      'admin' => UserRole.admin,
      _ => UserRole.user,
    },
    placeIds: ((m['placeIds'] ?? const []) as List)
        .map((e) => e.toString())
        .toList(),
    alertAhead: ((m['alertAhead'] ?? 2) as num).toInt().clamp(1, 3).toInt(),
    profilePhotoUrl: m['profilePhotoUrl'] as String?,
    isAnonymous: m['isAnonymous'] == true,
    activeTicketId: m['activeTicketId'] as String?,
    businessApplicationStatus: m['businessApplicationStatus'] as String?,
  );
}
