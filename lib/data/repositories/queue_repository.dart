import 'dart:async';

import '../../core/app_exception.dart';
import '../../core/result.dart';
import '../models/ticket.dart';
import '../services/queue_service.dart';

class QueueRepository {
  QueueRepository(this._service);

  final QueueService _service;

  Future<Result<Ticket>> joinQueue(
    String placeId, {
    bool priority = false,
  }) async {
    try {
      final m = await _service.joinQueue(
        placeId,
        priority: priority,
      );
      return Ok<Ticket>(Ticket.fromMap(m));
    } on AppException catch (e) {
      return Failure<Ticket>(e);
    } catch (_) {
      return const Failure<Ticket>(
        AppException(
          'Could not join the queue. Check your internet and try again.',
        ),
      );
    }
  }

  // Watch active ticket
  Stream<Ticket?> watchMyActiveTicket() => _service
      .watchMyActiveTicket()
      .map((m) => m == null ? null : Ticket.fromMap(m));

  // Watch waiting tickets
  Stream<List<Ticket>> watchWaiting(String placeId) => _service
      .watchWaitingTickets(placeId)
      .map((l) => l.map(Ticket.fromMap).toList());

  // Leave queue
  Future<Result<void>> leaveQueue(String ticketId) async {
    try {
      await _service.leaveQueue(ticketId);
      return const Ok<void>(null);
    } on AppException catch (e) {
      return Failure<void>(e);
    } catch (_) {
      return const Failure<void>(
        AppException('Could not leave the queue. Try again.'),
      );
    }
  }

  // Clear active ticket
  Future<void> clearActive() async {
    try {
      await _service.clearActiveTicket();
    } catch (_) {}
  }
}