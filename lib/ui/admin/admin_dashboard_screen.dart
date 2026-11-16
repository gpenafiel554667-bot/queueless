import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/stat_box.dart';
import '../../core/widgets/ticket_card.dart';
import 'admin_tab_state.dart';
import 'admin_view_model.dart';
import 'place_selector.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    final place = vm.place;

    Widget body;
    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(title: 'Something went wrong', message: vm.error!);
    } else if (place == null) {
      body = const EmptyState(
          title: 'No place selected',
                    message:
              'No place is assigned to your account. Contact the QueueLess developer.');
    } else {
      body = Column(children: [
        Expanded(
          child: ListView(children: [
            const PlaceSelector(),
            const SizedBox(height: 16),
            TicketCard(
              child: Column(children: [
                const Text('Now serving',
                    style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 8),
                QueueNumber(vm.current?.ticketNo ?? '-'),
              ]),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: StatBox('Waiting', '${vm.waitingCount}')),
              const SizedBox(width: 12),
              Expanded(child: StatBox('Total today', '${vm.totalToday}')),
            ]),
          ]),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () => context.read<AdminTabState>().go(1),
          child: const Text('Open Queue'),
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
              Row(children: [
                Expanded(
                  child: Text(place?.name ?? 'Admin dashboard',
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w700)),
                ),
                if (place != null)
                  StatusTag(
                    place.isOpen ? 'Open' : 'Closed',
                    place.isOpen
                        ? const Color(0xFFE0E8FF)
                        : AppColors.doneBg,
                    place.isOpen
                        ? const Color(0xFF1B3FCC)
                        : AppColors.doneFg,
                  ),
              ]),
              const SizedBox(height: 16),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}