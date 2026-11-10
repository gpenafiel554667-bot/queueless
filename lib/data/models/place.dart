class Place {
  const Place({
    required this.id,
    required this.name,
    required this.address,
    required this.type,
    required this.isOpen,
    required this.nowServing,
    required this.waitingCount,
  });

  final String id, name, address, type, nowServing;
  final bool isOpen;
  final int waitingCount;

  factory Place.fromMap(Map<String, dynamic> m) => Place(
        id: m['id'] as String,
        name: (m['name'] ?? '') as String,
        address: (m['address'] ?? '') as String,
        type: (m['type'] ?? '') as String,
        isOpen: (m['isOpen'] ?? false) as bool,
        nowServing: (m['nowServing'] ?? '-') as String,
        waitingCount: ((m['waitingCount'] ?? 0) as num).toInt(),
      );
}