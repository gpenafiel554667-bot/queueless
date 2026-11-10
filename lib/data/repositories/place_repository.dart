import '../../core/app_exception.dart';
import '../../core/result.dart';
import '../models/place.dart';
import '../services/place_service.dart';

class PlaceRepository {
  PlaceRepository(this._service);
  final PlaceService _service;

  Stream<List<Place>> watchPlaces() =>
      _service.watchPlaces().map((l) => l.map(Place.fromMap).toList());

  Stream<Place?> watchPlace(String id) => _service
      .watchPlace(id)
      .map((m) => m == null ? null : Place.fromMap(m));

  Future<Result<void>> seedIfEmpty() async {
    try {
      if (await _service.isEmpty()) await _service.seed(_demo);
      return const Ok<void>(null);
    } catch (_) {
      return const Failure<void>(AppException('Could not set up demo places.'));
    }
  }

  static const List<Map<String, dynamic>> _demo = [
    {
      'id': 'taguig-health-center',
      'name': 'Taguig Health Center',
      'address': 'Brgy. Ususan, Taguig',
      'type': 'Clinic',
      'isOpen': true,
      'prefix': 'A',
      'lastSeq': 26,
      'nowServing': 'A-014',
      'waitingCount': 12,
    },
    {
      'id': 'kuya-reys-barbershop',
      'name': "Kuya Rey's Barbershop",
      'address': 'BGC, Taguig',
      'type': 'Barbershop',
      'isOpen': true,
      'prefix': 'B',
      'lastSeq': 12,
      'nowServing': 'B-007',
      'waitingCount': 5,
    },
    {
      'id': 'taguig-city-hall',
      'name': 'Taguig City Hall',
      'address': 'Gen. Luna St, Taguig',
      'type': 'Government',
      'isOpen': true,
      'prefix': 'C',
      'lastSeq': 140,
      'nowServing': 'C-102',
      'waitingCount': 38,
    },
    {
      'id': 'lto-taguig',
      'name': 'LTO Taguig Branch',
      'address': 'Levi Mariano Ave, Taguig',
      'type': 'Government',
      'isOpen': false,
      'prefix': 'D',
      'lastSeq': 40,
      'nowServing': 'D-040',
      'waitingCount': 0,
    },
  ];
}