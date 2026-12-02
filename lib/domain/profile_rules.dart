/// Validation rules for the account details a person can edit themselves.
class ProfileRules {
  const ProfileRules._();

  static const maxNicknameLength = 40;

  static String? validateNickname(String value) {
    final nickname = value.trim();
    if (nickname.isEmpty) return 'Enter a nickname.';
    if (nickname.length > maxNicknameLength) {
      return 'Use 40 characters or fewer.';
    }
    return null;
  }
}
