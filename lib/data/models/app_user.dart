enum UserRole { user, admin, superAdmin }

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.placeIds = const [],
  });

  final String uid, email, displayName;
  final UserRole role;
  final List<String> placeIds;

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
      );
}