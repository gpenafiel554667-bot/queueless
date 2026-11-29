import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/ticket.dart';
import '../queue/ticket_status_tag.dart';
import 'admin_helpers.dart';
import 'admin_view_model.dart';

class ManageQueueScreen extends StatelessWidget {
  const ManageQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    return ListenableBuilder(
      listenable: Listenable.merge([
        vm.callNext,
        vm.finishCurrent,
        vm.skipCurrent,
        vm.removeCurrent,
        vm.removeTicket,
      ]),
      builder: (context, _) => _content(context, vm),
    );
  }

  Widget _content(BuildContext context, AdminViewModel vm) {
    final busy = vm.callNext.running ||
        vm.finishCurrent.running ||
        vm.skipCurrent.running ||
        vm.removeCurrent.running ||
        vm.removeTicket.running;

    Widget body;
    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(title: 'Something went wrong', message: vm.error!);
    } else if (vm.place == null) {
      body = const EmptyState(
          title: 'No place selected',
          message: 'Choose a place on the Dashboard.');
    } else {
      final next = vm.next;
      final label = vm.callNext.running
          ? 'Calling...'
          : vm.current != null
              ? 'Finish the current ticket first'
              : next == null
                  ? 'No one waiting'
                  : 'Call Next ${next.ticketNo}';
      body = Column(children: [
        Expanded(
          child: ListView(children: [
                      if (vm.suspended) ...[
              const HintLine(
                  'This business is suspended by the developer. Contact them to continue.'),
              const SizedBox(height: 16),
            ],
            if (vm.isEmptyQueue) ...[
              const HintLine('No one in line, nice!'),
              const SizedBox(height: 16),
            ],
            _serving(context, vm, busy),
            const SizedBox(height: 16),
            Text('Waiting (${vm.waitingCount})',
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final t in vm.waiting) _row(context, vm, t, busy),
          ]),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: (vm.canCallNext && !busy)
              ? () => runCommand(context, vm.callNext)
              : null,
          child: Text(label),
        ),
      ]);
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Manage Queue',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
              if (vm.place != null)
                Text(vm.place!.name,
                    style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 16),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }

  Widget _serving(BuildContext context, AdminViewModel vm, bool busy) {
    final cur = vm.current;
    final outlined = OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48));
    final red = OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      foregroundColor: AppColors.skippedFg,
      side: const BorderSide(color: AppColors.skippedFg),
    );
    return TicketCard(
      child: Column(children: [
        const Text('Now serving', style: TextStyle(color: AppColors.muted)),
        const SizedBox(height: 8),
        QueueNumber(cur?.ticketNo ?? '-'),
        const SizedBox(height: 12),
        if (cur != null)
          Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
            ticketStatusTag(cur.status),
            if (cur.priority)
              const StatusTag(
                  'Priority', Color(0xFFE0E8FF), Color(0xFF1B3FCC)),
          ])
        else
          const Text('No ticket is being served.',
              style: TextStyle(color: AppColors.muted)),
        if (cur != null) ...[
          const SizedBox(height: 16),
          if (vm.calledMinutes != null) ...[
            vm.noShowSuspected
                ? HintLine(
                    'Called ${vm.calledMinutes} min ago. If they are not here, tap Skip.')
                : Text('Called ${vm.calledMinutes} min ago',
                    style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 12),
          ],
          Row(children: [
            Expanded(
              child: OutlinedButton(
                style: outlined,
                onPressed:
                    busy ? null : () => runCommand(context, vm.finishCurrent),
                child: const Text('Done'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                style: red,
                onPressed: busy ? null : () => _skip(context, vm, cur),
                child: const Text('Skip'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                style: red,
                onPressed: busy ? null : () => _removeCurrent(context, vm, cur),
                child: const Text('Remove'),
              ),
            ),
          ]),
        ],
      ]),
    );
  }

  Future<void> _skip(
      BuildContext context, AdminViewModel vm, Ticket cur) async {
    final ok = await confirmDialog(context,
        title: 'Skip ${cur.ticketNo}?',
        message:
            'The customer will be marked as skipped and must join the queue again.',
        action: 'Skip');
    if (ok && context.mounted) await runCommand(context, vm.skipCurrent);
  }

  Future<void> _removeCurrent(
      BuildContext context, AdminViewModel vm, Ticket cur) async {
    final ok = await confirmDialog(context,
        title: 'Remove ${cur.ticketNo}?',
        message: 'This ticket will be taken out of the queue.',
        action: 'Remove');
    if (ok && context.mounted) await runCommand(context, vm.removeCurrent);
  }

  Future<void> _removeWaiting(
      BuildContext context, AdminViewModel vm, Ticket t) async {
    final ok = await confirmDialog(context,
        title: 'Remove ${t.ticketNo}?',
        message: 'This ticket will be taken out of the queue.',
        action: 'Remove');
    if (!ok || !context.mounted) return;
    await vm.removeTicket.execute(t);
    if (context.mounted) toastFailure(context, vm.removeTicket.result);
  }

  Widget _row(
      BuildContext context, AdminViewModel vm, Ticket t, bool busy) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3E7EF)),
      ),
      child: Row(children: [
        Text(t.ticketNo,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(width: 12),
        if (t.priority)
          const StatusTag('Priority', Color(0xFFE0E8FF), Color(0xFF1B3FCC)),
        const Spacer(),
        IconButton(
          tooltip: 'Remove ${t.ticketNo}',
          onPressed: busy ? null : () => _removeWaiting(context, vm, t),
          icon: const Icon(Icons.close),
        ),
      ]),
    );
  }
}