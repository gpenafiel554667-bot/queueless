import '../../domain/photo_rules.dart';

class Place {
  const Place({
    required this.id,
    required this.name,
    required this.address,
    required this.type,
    required this.isOpen,
    required this.nowServing,
    required this.waitingCount,
    this.prefix = 'Q',
    this.todayCount = 0,
    this.statsDate,
    this.serviceMinutes = 4,
    this.maxQueue = 0,
    this.priorityEnabled = true,
    this.suspended = false,
    this.serveDate,
    this.servedToday = 0,
    this.skippedToday = 0,
    this.waitTotal = 0,
    this.waitSamples = 0,
    this.serviceTotal = 0,
    this.serviceSamples = 0,
    this.photoUrls = const [],
  });

  final String id, name, address, type, nowServing, prefix;
  final bool isOpen, priorityEnabled, suspended;
  final int waitingCount, todayCount, serviceMinutes, maxQueue;
  final String? statsDate, serveDate;
  final int servedToday,
      skippedToday,
      waitTotal,
      waitSamples,
      serviceTotal,
      serviceSamples;
  final List<String> photoUrls;

  /// The first photo is the main one.
  String? get mainPhoto => photoUrls.isEmpty ? null : photoUrls.first;

  /// Open and not suspended by the developer.
  bool get acceptingQueue => isOpen && !suspended;

  /// BR-09: the queue has reached its maximum size.
  bool get isFull => maxQueue > 0 && waitingCount >= maxQueue;

  /// BR-10: people waiting times the place's service time.
  int get estimatedMinutes => waitingCount * serviceMinutes;

  /// Tickets issued today. The counter starts again when the date changes.
  int get totalToday => statsDate == dayKey(DateTime.now()) ? todayCount : 0;

  bool get _statsToday => serveDate == dayKey(DateTime.now());
  int get servedTodayCount => _statsToday ? servedToday : 0;
  int get skippedTodayCount => _statsToday ? skippedToday : 0;
  int? get avgWaitMinutes => (_statsToday && waitSamples > 0)
      ? (waitTotal / waitSamples).round()
      : null;
  int? get avgServiceMinutes => (_statsToday && serviceSamples > 0)
      ? (serviceTotal / serviceSamples).round()
      : null;

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static int _int(dynamic v, int fallback) =>
      v is num ? v.toInt() : fallback;

  factory Place.fromMap(Map<String, dynamic> m) => Place(
        id: m['id'] as String,
        name: (m['name'] ?? '') as String,
        address: (m['address'] ?? '') as String,
        type: (m['type'] ?? '') as String,
        isOpen: (m['isOpen'] ?? false) as bool,
        nowServing: (m['nowServing'] ?? '-') as String,
        waitingCount: _int(m['waitingCount'], 0),
        prefix: (m['prefix'] ?? 'Q') as String,
        todayCount: _int(m['todayCount'], 0),
        statsDate: m['statsDate'] as String?,
        serviceMinutes: _int(m['serviceMinutes'], 4),
        maxQueue: _int(m['maxQueue'], 0),
        priorityEnabled: (m['priorityEnabled'] ?? true) as bool,
        suspended: (m['suspended'] ?? false) as bool,
        serveDate: m['serveDate'] as String?,
        servedToday: _int(m['servedToday'], 0),
        skippedToday: _int(m['skippedToday'], 0),
        waitTotal: _int(m['waitTotal'], 0),
        waitSamples: _int(m['waitSamples'], 0),
        serviceTotal: _int(m['serviceTotal'], 0),
        serviceSamples: _int(m['serviceSamples'], 0),
        photoUrls: PhotoRules.clean((m['photoUrls'] ?? const []) as List),
      );
}