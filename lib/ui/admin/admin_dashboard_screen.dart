import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/stat_box.dart';
import '../../core/widgets/ticket_card.dart';
import 'admin_tab_state.dart';
import 'admin_view_model.dart';
import 'place_selector.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  String _min(int? v) => v == null ? '-' : '$v min';

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    final strings = AppStrings.of(context);
    final place = vm.place;

    Widget body;
    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(
        title: strings.text('Something went wrong'),
        message: vm.error!,
      );
    } else if (place == null) {
      body = EmptyState(
        title: strings.text('No place selected'),
        message: strings.text(
          'No place is assigned to your account. Contact the QueueLess developer.',
        ),
      );
    } else {
      body = Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                const PlaceSelector(),
                const SizedBox(height: 16),
                if (vm.suspended) ...[
                  HintLine(
                    strings.text(
                      'This business is suspended by the developer. Contact them to continue.',
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                TicketCard(
                  child: Column(
                    children: [
                      Text(
                        strings.text('Now serving'),
                        style: TextStyle(color: context.queueLessColors.muted),
                      ),
                      const SizedBox(height: 8),
                      QueueNumber(vm.current?.ticketNo ?? '-'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: StatBox(
                        strings.text('Waiting'),
                        '${vm.waitingCount}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatBox(
                        strings.text('Tickets today'),
                        '${vm.totalToday}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatBox(
                        strings.text('Served'),
                        '${place.servedTodayCount}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatBox(
                        strings.text('Skipped'),
                        '${place.skippedTodayCount}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatBox(
                        strings.text('Avg wait'),
                        _min(place.avgWaitMinutes),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatBox(
                        strings.text('Avg service'),
                        _min(place.avgServiceMinutes),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => context.read<AdminTabState>().go(1),
            child: Text(strings.text('Open Queue')),
          ),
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      place?.name ?? strings.text('Admin dashboard'),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (place != null)
                    vm.suspended
                        ? StatusTag(
                            strings.text('Suspended'),
                            context.queueLessColors.dangerSoft,
                            context.queueLessColors.danger,
                          )
                        : StatusTag(
                            strings.text(place.isOpen ? 'Open' : 'Closed'),
                            place.isOpen
                                ? context.queueLessColors.primarySoft
                                : context.queueLessColors.doneBackground,
                            place.isOpen
                                ? context.queueLessColors.primaryDark
                                : context.queueLessColors.doneForeground,
                          ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}
