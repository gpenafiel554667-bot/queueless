import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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
    final time = DateFormat('h:mm a').format(ticket.joinedAt ?? DateTime.now());
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              const HintLine('You are in. We will alert you when it is near.'),
              const SizedBox(height: 24),
              TicketCard(
                child: Column(children: [
                  const Text('Your queue number',
                      style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 8),
                  QueueNumber(ticket.ticketNo),
                  const SizedBox(height: 12),
                  const StatusTag(
                      'Waiting', AppColors.waitingBg, AppColors.waitingFg),
                  const SizedBox(height: 12),
                  Text(ticket.placeName,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('Joined at $time',
                      style: const TextStyle(color: AppColors.muted)),
                ]),
              ),
              const SizedBox(height: 16),
              const Text(
                'We only keep your name and queue records for this visit (RA 10173).',
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const Spacer(),
                           FilledButton(
                onPressed: () {
                  context.read<UserTabState>().go(1);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
                child: const Text('Track my queue'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  context.read<UserTabState>().go(0);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
                child: const Text('Back to places'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}