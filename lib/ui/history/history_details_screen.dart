import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/ticket.dart';
import '../../domain/queue_rules.dart';
import '../place/place_details_screen.dart';
import '../queue/ticket_status_tag.dart';

class HistoryDetailsScreen extends StatelessWidget {
  const HistoryDetailsScreen({super.key, required this.ticket});
  final Ticket ticket;

  String _time(DateTime? d) =>
      d == null ? '-' : DateFormat('MMM d, h:mm a').format(d);

  @override
  Widget build(BuildContext context) {
    final t = ticket;
    final waited = (t.joinedAt != null && t.calledAt != null)
        ? QueueRules.minutesBetween(t.joinedAt!, t.calledAt!)
        : null;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.queueLessColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text('Visit details'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    TicketCard(
                      child: Column(
                        children: [
                          Text(
                            'Your number',
                            style: TextStyle(
                              color: context.queueLessColors.muted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          QueueNumber(t.ticketNo),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              ticketStatusTag(context, t.status),
                              if (t.priority)
                                StatusTag(
                                  'Priority',
                                  context.queueLessColors.primarySoft,
                                  context.queueLessColors.primaryDark,
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            t.placeName,
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _Line('Joined', _time(t.joinedAt)),
                    _Line('Called', _time(t.calledAt)),
                    _Line('Finished', _time(t.finishedAt)),
                    if (waited != null) ...[
                      const SizedBox(height: 4),
                      HintLine(
                        'You waited about $waited min before being called.',
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PlaceDetailsScreen(placeId: t.placeId),
                  ),
                ),
                child: const Text('Join again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: context.queueLessColors.surfaceRaised,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: context.queueLessColors.border),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: context.queueLessColors.muted),
          ),
        ),
        Text(value, style: TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}
