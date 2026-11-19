enum AlertKind { almost, called, done, skipped }

class AppAlert {
  AppAlert({
    required this.kind,
    required this.title,
    required this.message,
    DateTime? at,
  }) : at = at ?? DateTime.now();

  final AlertKind kind;
  final String title, message;
  final DateTime at;
}