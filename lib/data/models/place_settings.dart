class PlaceSettings {
  const PlaceSettings({
    required this.serviceMinutes,
    required this.maxQueue,
    required this.priorityEnabled,
  });

  final int serviceMinutes;

  /// 0 means no limit.
  final int maxQueue;
  final bool priorityEnabled;
}