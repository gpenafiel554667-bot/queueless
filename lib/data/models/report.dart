enum ReportStatus {
  sent('sent', 'Sent'),
  inReview('in_review', 'In review'),
  fixed('fixed', 'Fixed');

  const ReportStatus(this.code, this.label);
  final String code, label;

  static ReportStatus fromCode(String? c) => ReportStatus.values
      .firstWhere((s) => s.code == c, orElse: () => ReportStatus.sent);
}

enum ReportCategory {
  wrongNumber('wrong_number', 'Wrong queue number'),
  noAlert('no_alert', 'No alert received'),
  appProblem('app_problem', 'App is slow or crashing'),
  business('business', 'Problem with a business'),
  other('other', 'Other');

  const ReportCategory(this.code, this.label);
  final String code, label;

  static ReportCategory fromCode(String? c) => ReportCategory.values
      .firstWhere((e) => e.code == c, orElse: () => ReportCategory.other);
}

class Report {
  const Report({
    required this.id,
    required this.category,
    required this.message,
    required this.status,
    required this.role,
    this.email = '',
    this.createdAt,
  });

  final String id, message, role, email;
  final ReportCategory category;
  final ReportStatus status;
  final DateTime? createdAt;

  factory Report.fromMap(Map<String, dynamic> m) => Report(
        id: m['id'] as String,
        category: ReportCategory.fromCode(m['category'] as String?),
        message: (m['message'] ?? '') as String,
        status: ReportStatus.fromCode(m['status'] as String?),
        role: (m['role'] ?? 'user') as String,
        email: (m['userEmail'] ?? '') as String,
        createdAt: m['createdAt'] is DateTime ? m['createdAt'] as DateTime : null,
      );
}

class FeedbackEntry {
  const FeedbackEntry({
    required this.id,
    required this.rating,
    required this.message,
    required this.role,
    this.createdAt,
  });

  final String id, message, role;
  final int rating;
  final DateTime? createdAt;

  factory FeedbackEntry.fromMap(Map<String, dynamic> m) => FeedbackEntry(
        id: m['id'] as String,
        rating: ((m['rating'] ?? 0) as num).toInt(),
        message: (m['message'] ?? '') as String,
        role: (m['role'] ?? 'user') as String,
        createdAt: m['createdAt'] is DateTime ? m['createdAt'] as DateTime : null,
      );
}