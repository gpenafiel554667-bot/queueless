/// Business types are free text. A few common ones are suggested.
class BusinessTypes {
  const BusinessTypes._();

  static const suggestions = ['Clinic', 'Barbershop', 'Salon', 'Government'];
  static const defaultType = 'Barbershop';
  static const maxLength = 30;

  static final _allowed = RegExp(r"^[\p{L}\p{N} &'./-]+$", unicode: true);

  /// Trims, removes extra spaces, matches a suggestion ignoring case,
  /// or capitalizes the first letter of each word.
  static String normalize(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    for (final s in suggestions) {
      if (s.toLowerCase() == cleaned.toLowerCase()) return s;
    }
    return cleaned
        .split(' ')
        .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  static bool isSuggestion(String type) =>
      suggestions.any((s) => s.toLowerCase() == type.trim().toLowerCase());

  /// Returns a message if the type is not acceptable, or null if it is fine.
  static String? validate(String raw) {
    final t = normalize(raw);
    if (t.isEmpty) return 'Choose or type the kind of business.';
    if (t.length > maxLength) {
      return 'The business type is too long ($maxLength characters at most).';
    }
    if (!_allowed.hasMatch(t)) {
      return 'Use only letters, numbers, spaces, and & . / - in the business type.';
    }
    if (t.toLowerCase() == 'all') {
      return 'Please use a different name. "All" is already used by the filter.';
    }
    return null;
  }
}