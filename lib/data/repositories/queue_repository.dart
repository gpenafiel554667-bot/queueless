import '../../core/app_exception.dart';
import '../../core/result.dart';
import '../models/ticket.dart';
import '../services/queue_service.dart';

class QueueRepository {
  QueueRepository(this._service);
  final QueueService _service;

  Future<Result<Ticket>> joinQueue(String placeId,
      {bool priority = false}) async {
    try {
      final m = await _service.joinQueue(placeId, priority: priority);
      return Ok<Ticket>(Ticket.fromMap(m));
    } on AppException catch (e) {
      return Failure<Ticket>(e);
    } catch (_) {
      return const Failure<Ticket>(AppException(
          'Could not join the queue. Check your internet and try again.'));
    }
  }
}