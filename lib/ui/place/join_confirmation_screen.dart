import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/ticket.dart';

import 'package:provider/provider.dart';

import '../user/user_tab_state.dart';

class JoinConfirmationScreen extends StatelessWidget {
  const JoinConfirmationScreen({super.key, required this.ticket});
  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final time = DateFormat('h:mm a').format(ticket.joinedAt ?? DateTime.now());
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              HintLine(
                strings.text('You are in. We will alert you when it is near.'),
              ),
              const SizedBox(height: 24),
              TicketCard(
                child: Column(
                  children: [
                    Text(
                      strings.text('Your queue number'),
                      style: TextStyle(color: context.queueLessColors.muted),
                    ),
                    const SizedBox(height: 8),
                    QueueNumber(ticket.ticketNo),
                    const SizedBox(height: 12),
                    StatusTag(
                      strings.text('Waiting'),
                      context.queueLessColors.waitingBackground,
                      context.queueLessColors.waitingForeground,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      ticket.placeName,
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings
                          .text('Joined at {time}')
                          .replaceAll('{time}', time),
                      style: TextStyle(color: context.queueLessColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                strings.text(
                  'We only keep your name and queue records for this visit (RA 10173).',
                ),
                style: TextStyle(
                  color: context.queueLessColors.muted,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () {
                  context.read<UserTabState>().go(1);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
                child: Text(strings.text('Track my queue')),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  context.read<UserTabState>().go(0);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
                child: Text(strings.text('Back to places')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
