import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/app_alert.dart';
import '../admin/admin_helpers.dart';
import 'alerts_view_model.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  StatusTag _tag(BuildContext context, AlertKind k, AppStrings strings) =>
      switch (k) {
        AlertKind.almost => StatusTag(
          strings.text('Soon'),
          context.queueLessColors.waitingBackground,
          context.queueLessColors.waitingForeground,
        ),
        AlertKind.called => StatusTag(
          strings.text('Called'),
          context.queueLessColors.calledBackground,
          context.queueLessColors.calledForeground,
        ),
        AlertKind.done => StatusTag(
          strings.text('Done'),
          context.queueLessColors.doneBackground,
          context.queueLessColors.doneForeground,
        ),
        AlertKind.skipped => StatusTag(
          strings.text('Skipped'),
          context.queueLessColors.dangerSoft,
          context.queueLessColors.danger,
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
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              Text(
                strings.text('Alert me when this many people are ahead'),
                style: TextStyle(fontWeight: FontWeight.w700),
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
                        selectedColor: context.queueLessColors.primary,
                        backgroundColor: context.queueLessColors.doneBackground,
                        labelStyle: TextStyle(
                          color: vm.ahead == n
                              ? context.queueLessColors.onPrimary
                              : context.queueLessColors.doneForeground,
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
              ListenableBuilder(
                listenable: vm.enablePhoneNotifications,
                builder: (context, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      onPressed: vm.enablePhoneNotifications.running
                          ? null
                          : () async {
                              await vm.enablePhoneNotifications.execute();
                              if (!context.mounted) return;
                              final result = vm.enablePhoneNotifications.result;
                              if (result is Failure<void>) {
                                toastFailure(context, result);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(strings.text(
                                      'Phone notifications are enabled for queue updates.',
                                    )),
                                  ),
                                );
                              }
                            },
                      icon: vm.enablePhoneNotifications.running
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.notifications_active_outlined),
                      label: Text(strings.text('Enable phone notifications')),
                    ),
                    const SizedBox(height: 8),
                    HintLine(strings.text(
                      'Allow notifications on this phone to receive queue updates while QueueLess is in the background.',
                    )),
                  ],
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
                              color: context.queueLessColors.surfaceRaised,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: context.queueLessColors.border,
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
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(strings.text(a.message)),
                                      const SizedBox(height: 4),
                                      Text(
                                        DateFormat('h:mm a').format(a.at),
                                        style: TextStyle(
                                          color: context.queueLessColors.muted,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _tag(context, a.kind, strings),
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
