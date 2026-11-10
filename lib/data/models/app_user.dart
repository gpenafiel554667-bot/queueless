enum UserRole { user, admin }

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
  });

  final String uid, email, displayName;
  final UserRole role;

  factory AppUser.fromMap(String uid, Map<String, dynamic> m) => AppUser(
        uid: uid,
        email: (m['email'] ?? '') as String,
        displayName: (m['displayName'] ?? '') as String,
        role: m['role'] == 'admin' ? UserRole.admin : UserRole.user,
      );
}