import '../../core/app_exception.dart';
import '../../core/result.dart';
import '../models/place_settings.dart';
import '../models/ticket.dart';
import '../services/admin_service.dart';

class AdminRepository {
  AdminRepository(this._service);
  final AdminService _service;

  Stream<List<Ticket>> watchActive(String placeId) => _service
      .watchActiveTickets(placeId)
      .map((l) => l.map(Ticket.fromMap).toList());

  Future<Result<void>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Ok<void>(null);
    } on AppException catch (e) {
      return Failure<void>(e);
    } catch (_) {
      return const Failure<void>(
        AppException(
          'Something went wrong. Check your internet and try again.',
        ),
      );
    }
  }

  Future<Result<void>> call(String placeId, String ticketId) =>
      _guard(() => _service.callTicket(placeId, ticketId));

  Future<Result<void>> close(
    String placeId,
    String ticketId,
    TicketStatus status,
  ) => _guard(() => _service.closeTicket(placeId, ticketId, status.name));

  Future<Result<void>> setOpen(String placeId, bool open) =>
      _guard(() => _service.setOpen(placeId, open));

  Future<Result<void>> saveSettings(String placeId, PlaceSettings s) => _guard(
    () => _service.updateSettings(
      placeId,
      serviceMinutes: s.serviceMinutes,
      maxQueue: s.maxQueue,
      priorityEnabled: s.priorityEnabled,
    ),
  );

  Future<Result<void>> savePhotos(String placeId, List<String> urls) =>
      _guard(() => _service.setPhotos(placeId, urls));

  Future<Result<void>> closeDay(String placeId) =>
      _guard(() => _service.closeDay(placeId));
}
