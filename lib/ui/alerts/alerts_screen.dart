import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/app_alert.dart';
import '../admin/admin_helpers.dart';
import 'alerts_view_model.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  StatusTag _tag(AlertKind k, AppStrings strings) => switch (k) {
    AlertKind.almost => StatusTag(
      strings.text('Soon'),
      AppColors.waitingBg,
      AppColors.waitingFg,
    ),
    AlertKind.called => StatusTag(
      strings.text('Called'),
      AppColors.calledBg,
      AppColors.calledFg,
    ),
    AlertKind.done => StatusTag(
      strings.text('Done'),
      AppColors.doneBg,
      AppColors.doneFg,
    ),
    AlertKind.skipped => StatusTag(
      strings.text('Skipped'),
      AppColors.skippedBg,
      AppColors.skippedFg,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AlertsViewModel>();
    final strings = AppStrings.of(context);
    final items = vm.items;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.text('Alerts'),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                strings.text('Alert me when this many people are ahead'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              ListenableBuilder(
                listenable: vm.setAhead,
                builder: (context, _) => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final n in const [3, 2, 1])
                      ChoiceChip(
                        label: Text(
                          '$n ${strings.text(n == 1 ? 'person' : 'people')}',
                        ),
                        selected: vm.ahead == n,
                        showCheckmark: false,
                        selectedColor: AppColors.blue,
                        backgroundColor: const Color(0xFFE8EBF1),
                        labelStyle: TextStyle(
                          color: vm.ahead == n
                              ? Colors.white
                              : AppColors.doneFg,
                          fontWeight: FontWeight.w700,
                        ),
                        side: BorderSide.none,
                        shape: const StadiumBorder(),
                        onSelected: vm.setAhead.running
                            ? null
                            : (_) async {
                                await vm.setAhead.execute(n);
                                if (context.mounted) {
                                  toastFailure(context, vm.setAhead.result);
                                }
                              },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              HintLine(
                strings.text(
                  'Alerts show while the app is open. Alerts when the app is closed are planned.',
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: items.isEmpty
                    ? EmptyState(
                        title: strings.text('No alerts yet'),
                        message: strings.text(
                          'Alerts show up here while you are in a queue.',
                        ),
                      )
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final a = items[i];
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFE3E7EF),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        strings.text(a.title),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(strings.text(a.message)),
                                      const SizedBox(height: 4),
                                      Text(
                                        DateFormat('h:mm a').format(a.at),
                                        style: const TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _tag(a.kind, strings),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
