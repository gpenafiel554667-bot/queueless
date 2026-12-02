import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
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
    final strings = AppStrings.of(context);
    final busy =
        vm.callNext.running ||
        vm.finishCurrent.running ||
        vm.skipCurrent.running ||
        vm.removeCurrent.running ||
        vm.removeTicket.running;

    Widget body;
    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(
        title: strings.text('Something went wrong'),
        message: vm.error!,
      );
    } else if (vm.place == null) {
      body = EmptyState(
        title: strings.text('No place selected'),
        message: strings.text('Choose a place on the Dashboard.'),
      );
    } else {
      final next = vm.next;
      body = Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                if (vm.suspended) ...[
                  HintLine(
                    strings.text(
                      'This business is suspended by the developer. Contact them to continue.',
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (vm.isEmptyQueue) ...[
                  HintLine(strings.text('No one in line, nice!')),
                  const SizedBox(height: 16),
                ],
                _serving(context, vm, busy),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.text('Waiting list'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${vm.waitingCount}',
                      style: TextStyle(
                        color: context.queueLessColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (vm.waiting.isEmpty)
                  Text(
                    strings.text('Waiting tickets will appear here.'),
                    style: TextStyle(color: context.queueLessColors.muted),
                  )
                else
                  for (var i = 0; i < vm.waiting.length; i++)
                    _row(context, vm, vm.waiting[i], busy, i + 1),
              ],
            ),
          ),
          if (vm.current == null) ...[
            const SizedBox(height: 8),
            PrimaryButton(
              label: vm.suspended
                  ? strings.text('Business suspended')
                  : next == null
                  ? strings.text('No one waiting')
                  : strings
                        .text('Call Next {ticket}')
                        .replaceAll('{ticket}', next.ticketNo),
              loadingLabel: strings.text('Calling...'),
              loading: vm.callNext.running,
              icon: Icons.notifications_active_outlined,
              onPressed: vm.canCallNext && !busy
                  ? () => runCommand(context, vm.callNext)
                  : null,
            ),
          ],
        ],
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.text('Manage Queue'),
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
              ),
              if (vm.place != null)
                Text(
                  vm.place!.name,
                  style: TextStyle(color: context.queueLessColors.muted),
                ),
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
    final red = OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      foregroundColor: context.queueLessColors.danger,
      side: BorderSide(color: context.queueLessColors.danger),
    );
    return TicketCard(
      child: Column(
        children: [
          Text(
            AppStrings.of(context).text('NOW SERVING'),
            style: TextStyle(
              color: context.queueLessColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          QueueNumber(cur?.ticketNo ?? '-'),
          const SizedBox(height: 12),
          if (cur != null)
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ticketStatusTag(
                  context,
                  cur.status,
                  strings: AppStrings.of(context),
                ),
                if (cur.priority)
                  StatusTag(
                    AppStrings.of(context).text('Priority'),
                    context.queueLessColors.primarySoft,
                    context.queueLessColors.primaryDark,
                  ),
              ],
            )
          else
            Text(
              AppStrings.of(context).text('No ticket is being served.'),
              style: TextStyle(color: context.queueLessColors.muted),
            ),
          if (cur != null) ...[
            const SizedBox(height: 16),
            if (vm.calledMinutes != null) ...[
              vm.noShowSuspected
                  ? HintLine(
                      AppStrings.of(context)
                          .text(
                            'Called {minutes} min ago. If they are not here, tap Skip.',
                          )
                          .replaceAll('{minutes}', '${vm.calledMinutes}'),
                    )
                  : Text(
                      AppStrings.of(context)
                          .text('Called {minutes} min ago')
                          .replaceAll('{minutes}', '${vm.calledMinutes}'),
                      style: TextStyle(color: context.queueLessColors.muted),
                    ),
              const SizedBox(height: 12),
            ],
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: busy
                  ? null
                  : () => runCommand(context, vm.finishCurrent),
              icon: Icon(Icons.check_circle_outline),
              label: Text(AppStrings.of(context).text('Done')),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: red,
                    onPressed: busy ? null : () => _skip(context, vm, cur),
                    child: Text(AppStrings.of(context).text('Skip')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    style: red,
                    onPressed: busy
                        ? null
                        : () => _removeCurrent(context, vm, cur),
                    child: Text(AppStrings.of(context).text('Remove')),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _skip(
    BuildContext context,
    AdminViewModel vm,
    Ticket cur,
  ) async {
    final strings = AppStrings.of(context);
    final ok = await confirmDialog(
      context,
      title: strings
          .text('Skip {ticket}?')
          .replaceAll('{ticket}', cur.ticketNo),
      message: strings.text(
        'The customer will be marked as skipped and must join the queue again.',
      ),
      action: strings.text('Skip'),
    );
    if (ok && context.mounted) await runCommand(context, vm.skipCurrent);
  }

  Future<void> _removeCurrent(
    BuildContext context,
    AdminViewModel vm,
    Ticket cur,
  ) async {
    final strings = AppStrings.of(context);
    final ok = await confirmDialog(
      context,
      title: strings
          .text('Remove {ticket}?')
          .replaceAll('{ticket}', cur.ticketNo),
      message: strings.text('This ticket will be taken out of the queue.'),
      action: strings.text('Remove'),
    );
    if (ok && context.mounted) await runCommand(context, vm.removeCurrent);
  }

  Future<void> _removeWaiting(
    BuildContext context,
    AdminViewModel vm,
    Ticket t,
  ) async {
    final strings = AppStrings.of(context);
    final ok = await confirmDialog(
      context,
      title: strings
          .text('Remove {ticket}?')
          .replaceAll('{ticket}', t.ticketNo),
      message: strings.text('This ticket will be taken out of the queue.'),
      action: strings.text('Remove'),
    );
    if (!ok || !context.mounted) return;
    await vm.removeTicket.execute(t);
    if (context.mounted) toastFailure(context, vm.removeTicket.result);
  }

  Widget _row(
    BuildContext context,
    AdminViewModel vm,
    Ticket t,
    bool busy,
    int position,
  ) {
    final strings = AppStrings.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      decoration: BoxDecoration(
        color: context.queueLessColors.surfaceRaised,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.queueLessColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.queueLessColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$position',
              style: TextStyle(
                color: context.queueLessColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            t.ticketNo,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          if (t.priority) ...[
            const SizedBox(width: 8),
            StatusTag(
              strings.text('Priority'),
              context.queueLessColors.primarySoft,
              context.queueLessColors.primaryDark,
            ),
          ],
          const Spacer(),
          IconButton(
            tooltip: strings
                .text('Remove {ticket}')
                .replaceAll('{ticket}', t.ticketNo),
            onPressed: busy ? null : () => _removeWaiting(context, vm, t),
            icon: Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}
