import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/ticket.dart';
import '../../data/repositories/place_repository.dart';
import '../../data/repositories/queue_repository.dart';
import '../user/user_tab_state.dart';
import 'my_queue_view_model.dart';
import 'ticket_status_tag.dart';

class MyQueueScreen extends StatelessWidget {
  const MyQueueScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (c) => MyQueueViewModel(
          queues: c.read<QueueRepository>(),
          places: c.read<PlaceRepository>(),
        ),
        child: const _View(),
      );
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyQueueViewModel>();
    final t = vm.ticket;
    Widget body;
    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(title: 'Something went wrong', message: vm.error!);
    } else if (t == null) {
      body = Column(children: [
        const Expanded(
          child: EmptyState(
            title: 'You are not in a queue',
            message: 'Find a place and join from Home.',
          ),
        ),
        FilledButton(
          onPressed: () => context.read<UserTabState>().go(0),
          child: const Text('Find a place'),
        ),
      ]);
    } else {
      body = _TicketView(vm: vm, ticket: t);
    }
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('My Queue',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketView extends StatelessWidget {
  const _TicketView({required this.vm, required this.ticket});
  final MyQueueViewModel vm;
  final Ticket ticket;

  String _hint() {
    final ahead = vm.peopleAhead;
    switch (ticket.status) {
      case TicketStatus.waiting:
        if (ahead == 0) return 'You are next. Stay close to the counter.';
        if (ahead <= 2) {
          return 'Almost your turn, $ahead ${ahead == 1 ? 'person' : 'people'} ahead!';
        }
        return 'You are in line. This screen updates by itself.';
      case TicketStatus.called:
        return 'It is your turn! Please go to the counter.';
      case TicketStatus.done:
        return 'All done. Thank you for waiting.';
      case TicketStatus.skipped:
        return 'You were skipped. You can join the queue again.';
      case TicketStatus.removed:
        return 'You left this queue.';
    }
  }

  Future<void> _confirmLeave(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave the queue?'),
        content: Text(
            'You will lose your number ${ticket.ticketNo}. You can join again later, but at the end of the line.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Stay')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Leave',
                  style: TextStyle(color: AppColors.skippedFg))),
        ],
      ),
    );
    if (ok != true) return;
    await vm.leave.execute();
    final r = vm.leave.result;
    if (r is Failure<void> && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(r.error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final waiting = ticket.status == TicketStatus.waiting;
    final filled = (5 - vm.peopleAhead).clamp(1, 5);
    return Column(children: [
      Expanded(
        child: ListView(children: [
          HintLine(_hint()),
          const SizedBox(height: 16),
          TicketCard(
            child: Column(children: [
              const Text('Your number',
                  style: TextStyle(color: AppColors.muted)),
              const SizedBox(height: 8),
              QueueNumber(ticket.ticketNo),
              const SizedBox(height: 12),
              ticketStatusTag(ticket.status),
              const SizedBox(height: 12),
              Text(ticket.placeName,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ]),
          ),
          if (waiting) ...[
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < 5; i++)
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        i < filled ? AppColors.blue : const Color(0xFFCBD5E1),
                  ),
                ),
            ]),
          ],
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
                child: _Stat(
                    'People ahead', waiting ? '${vm.peopleAhead}' : '-')),
            const SizedBox(width: 12),
            Expanded(child: _Stat('Now serving', vm.nowServing)),
          ]),
          if (waiting) ...[
            const SizedBox(height: 12),
            Text(
              vm.peopleAhead == 0
                  ? 'You are next.'
                  : 'Estimated wait: about ${vm.estimatedMinutes} min',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
          ],
        ]),
      ),
      const SizedBox(height: 8),
      if (vm.canLeave)
        ListenableBuilder(
          listenable: vm.leave,
          builder: (context, _) => OutlinedButton(
            onPressed: vm.leave.running ? null : () => _confirmLeave(context),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              foregroundColor: AppColors.skippedFg,
              side: const BorderSide(color: AppColors.skippedFg, width: 2),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              textStyle:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            child: Text(vm.leave.running ? 'Leaving...' : 'Leave Queue'),
          ),
        )
      else
        FilledButton(
          onPressed: () async {
            await vm.dismissFinished();
            if (context.mounted) context.read<UserTabState>().go(0);
          },
          child: const Text('Back to places'),
        ),
    ]);
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE3E7EF)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 4),
          Text(value,
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
        ]),
      );
}