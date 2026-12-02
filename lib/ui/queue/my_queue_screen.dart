import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/ticket.dart';
import '../user/user_tab_state.dart';
import 'my_queue_view_model.dart';
import 'ticket_status_tag.dart';

class MyQueueScreen extends StatelessWidget {
  const MyQueueScreen({super.key});

  @override
  Widget build(BuildContext context) => const _View();
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyQueueViewModel>();
    final strings = AppStrings.of(context);
    final t = vm.ticket;
    Widget body;
    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(
        title: strings.text('Something went wrong'),
        message: vm.error!,
      );
    } else if (t == null) {
      body = EmptyState(
        title: strings.text('You are not in a queue'),
        message: strings.text('Find a place and join the line from Home.'),
        actionLabel: strings.text('Find a place'),
        onAction: () => context.read<UserTabState>().go(0),
      );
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
              Text(strings.text('My Queue'), style: AppText.title),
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

  String _hint(AppStrings strings) {
    final ahead = vm.peopleAhead;
    switch (ticket.status) {
      case TicketStatus.waiting:
        if (ahead == 0) {
          return strings.text('You are next. Stay close to the counter.');
        }
        if (ahead <= 2) {
          return strings
              .text('Almost your turn, {ahead} {people} ahead!')
              .replaceAll('{ahead}', '$ahead')
              .replaceAll(
                '{people}',
                strings.text(ahead == 1 ? 'person' : 'people'),
              );
        }
        return strings.text('You are in line. This screen updates by itself.');
      case TicketStatus.called:
        return strings.text('It is your turn! Please go to the counter.');
      case TicketStatus.done:
        return strings.text('All done. Thank you for waiting.');
      case TicketStatus.skipped:
        return strings.text('You were skipped. You can join the queue again.');
      case TicketStatus.removed:
        return strings.text('You left this queue.');
    }
  }

  Future<void> _confirmLeave(BuildContext context) async {
    final strings = AppStrings.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.text('Leave the queue?')),
        content: Text(
          strings
              .text(
                'You will lose your number {ticket}. You can join again later, but at the end of the line.',
              )
              .replaceAll('{ticket}', ticket.ticketNo),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(strings.text('Stay')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              strings.text('Leave'),
              style: TextStyle(color: context.queueLessColors.danger),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    HapticFeedback.mediumImpact();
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
    final called = ticket.status == TicketStatus.called;
    final filled = (5 - vm.peopleAhead).clamp(1, 5);
    final strings = AppStrings.of(context);
    final hint = _hint(strings);

    return Column(
      children: [
        Expanded(
          child: ListView(
            children: [
              AnimatedSwitcher(
                duration: motionDuration(
                  context,
                  const Duration(milliseconds: 250),
                ),
                child: KeyedSubtree(key: ValueKey(hint), child: HintLine(hint)),
              ),
              const SizedBox(height: 16),
              PulseGlow(
                active: called,
                color: context.queueLessColors.calledForeground,
                child: TicketCard(
                  child: Column(
                    children: [
                      Text(
                        strings.text('Your number'),
                        style: TextStyle(color: context.queueLessColors.muted),
                      ),
                      const SizedBox(height: 8),
                      AnimatedQueueNumber(ticket.ticketNo),
                      const SizedBox(height: 12),
                      AnimatedSwitcher(
                        duration: motionDuration(
                          context,
                          const Duration(milliseconds: 250),
                        ),
                        transitionBuilder: (child, anim) => ScaleTransition(
                          scale: anim,
                          child: FadeTransition(opacity: anim, child: child),
                        ),
                        child: KeyedSubtree(
                          key: ValueKey(ticket.status),
                          child: ticketStatusTag(
                            context,
                            ticket.status,
                            strings: strings,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        ticket.placeName,
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
              if (waiting) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 5; i++)
                      AnimatedContainer(
                        duration: motionDuration(
                          context,
                          const Duration(milliseconds: 300),
                        ),
                        curve: Curves.easeOut,
                        width: i < filled ? 16 : 14,
                        height: i < filled ? 16 : 14,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < filled
                              ? context.queueLessColors.primary
                              : context.queueLessColors.border,
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      strings.text('People ahead'),
                      waiting ? '${vm.peopleAhead}' : '-',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Stat(strings.text('Now serving'), vm.nowServing),
                  ),
                ],
              ),
              if (waiting) ...[
                const SizedBox(height: 12),
                Text(
                  vm.peopleAhead == 0
                      ? strings.text('You are next.')
                      : strings
                            .text('Estimated wait: about {minutes} min')
                            .replaceAll('{minutes}', '${vm.estimatedMinutes}'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.queueLessColors.muted),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (vm.canLeave)
          ListenableBuilder(
            listenable: vm.leave,
            builder: (context, _) => OutlinedButton(
              onPressed: vm.leave.running ? null : () => _confirmLeave(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: context.queueLessColors.danger,
                side: BorderSide(
                  color: context.queueLessColors.danger,
                  width: 2,
                ),
              ),
              child: Text(
                vm.leave.running
                    ? strings.text('Leaving…')
                    : strings.text('Leave Queue'),
              ),
            ),
          )
        else
          FilledButton(
            onPressed: () async {
              await vm.dismissFinished();
              if (context.mounted) context.read<UserTabState>().go(0);
            },
            child: Text(strings.text('Back to places')),
          ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.queueLessColors.surfaceRaised,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: context.queueLessColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: context.queueLessColors.muted)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
