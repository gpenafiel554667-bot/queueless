import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/ticket.dart';
import '../../data/repositories/history_repository.dart';
import '../queue/ticket_status_tag.dart';
import 'history_details_screen.dart';
import 'history_view_model.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => HistoryViewModel(c.read<HistoryRepository>()),
    child: const _View(),
  );
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HistoryViewModel>();
    final strings = AppStrings.of(context);
    Widget body;
    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(
        title: strings.text('Something went wrong'),
        message: vm.error!,
      );
    } else if (vm.tickets.isEmpty) {
      body = EmptyState(
        title: strings.text('No history yet'),
        message: strings.text('Your finished visits will show here.'),
      );
    } else {
      body = ListView.separated(
        itemCount: vm.tickets.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) => _Card(ticket: vm.tickets[i]),
      );
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.queueLessColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text(strings.text('Queue history')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: body,
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.ticket});
  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final when = ticket.joinedAt == null
        ? ''
        : DateFormat('MMM d, h:mm a').format(ticket.joinedAt!);
    return Material(
      color: context.queueLessColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: context.queueLessColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => HistoryDetailsScreen(ticket: ticket),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.ticketNo,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ticket.placeName,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (when.isNotEmpty)
                      Text(
                        when,
                        style: TextStyle(
                          color: context.queueLessColors.muted,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ticketStatusTag(
                context,
                ticket.status,
                strings: AppStrings.of(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
