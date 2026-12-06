import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/place.dart';
import '../../data/models/place_settings.dart';
import '../../domain/queue_rules.dart';
import 'admin_helpers.dart';
import 'admin_view_model.dart';
import 'place_selector.dart';
import '../shared/place_photos_screen.dart';

class PlaceSettingsScreen extends StatelessWidget {
  const PlaceSettingsScreen({super.key});

  BoxDecoration _card(BuildContext context) => BoxDecoration(
    color: context.queueLessColors.surfaceRaised,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: context.queueLessColors.border),
  );

  Future<void> _closeDay(BuildContext context, AdminViewModel vm) async {
    final strings = AppStrings.of(context);
    final ok = await confirmDialog(
      context,
      title: strings.text('Close the day?'),
      message: strings
          .text(
            'Everyone still in line ({waiting} waiting) is removed, the place closes, and tomorrow starts fresh.',
          )
          .replaceAll('{waiting}', '${vm.waitingCount}'),
      action: strings.text('Close day'),
    );
    if (!ok || !context.mounted) return;
    await vm.closeDay.execute();
    if (!context.mounted) return;
    toastFailure(context, vm.closeDay.result);
    if (vm.closeDay.completed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.text('Day closed. Tomorrow starts fresh.')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    final strings = AppStrings.of(context);
    final place = vm.place;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.text('Place Settings'),
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    const PlaceSelector(),
                    const SizedBox(height: 16),
                    if (place != null) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: _card(context),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              place.name,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${place.address} - ${place.type}',
                              style: TextStyle(
                                color: context.queueLessColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (vm.suspended) ...[
                        HintLine(
                          strings.text(
                            'This business is suspended by the developer. Settings are locked.',
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      ListenableBuilder(
                        listenable: vm.setOpen,
                        builder: (context, _) => SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            strings.text('Open for queueing'),
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            strings.text(
                              place.isOpen
                                  ? 'Customers can join the queue.'
                                  : 'Closed. Customers cannot join.',
                            ),
                          ),
                          value: place.isOpen,
                          onChanged: (vm.setOpen.running || vm.suspended)
                              ? null
                              : (v) async {
                                  await vm.setOpen.execute(v);
                                  if (context.mounted) {
                                    toastFailure(context, vm.setOpen.result);
                                  }
                                },
                        ),
                      ),
                      const SizedBox(height: 8),
                      _SettingsForm(
                        key: ValueKey(place.id),
                        place: place,
                        vm: vm,
                      ),
                      const SizedBox(height: 16),
                      Card(
                        color: context.queueLessColors.surfaceRaised,
                        child: ListTile(
                          leading: const Icon(Icons.photo_library_outlined),
                          title: Text(strings.text('Manage place photos')),
                          subtitle: Text(
                            strings.text(
                              'Add up to four Cloudinary photos for your listing.',
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          enabled: !vm.suspended,
                          onTap: vm.suspended
                              ? null
                              : () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => PlacePhotosScreen(
                                      placeId: place.id,
                                      ownerMode: true,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ListenableBuilder(
                        listenable: vm.closeDay,
                        builder: (context, _) => OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(56),
                            foregroundColor: context.queueLessColors.danger,
                            side: BorderSide(
                              color: context.queueLessColors.danger,
                            ),
                          ),
                          onPressed: (vm.closeDay.running || vm.suspended)
                              ? null
                              : () => _closeDay(context, vm),
                          child: Text(
                            vm.closeDay.running
                                ? strings.text('Closing...')
                                : strings.text('Close the day'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      HintLine(
                        strings.text(
                          'Closing the day removes everyone still in line and closes the place. Do it at the end of each day.',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsForm extends StatefulWidget {
  const _SettingsForm({super.key, required this.place, required this.vm});
  final Place place;
  final AdminViewModel vm;

  @override
  State<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<_SettingsForm> {
  late int _minutes = widget.place.serviceMinutes;
  late final _max = TextEditingController(text: '${widget.place.maxQueue}');
  late bool _priority = widget.place.priorityEnabled;

  @override
  void dispose() {
    _max.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final vm = widget.vm;
    final maxQueue = int.tryParse(_max.text.trim()) ?? -1;
    await vm.saveSettings.execute(
      PlaceSettings(
        serviceMinutes: _minutes,
        maxQueue: maxQueue,
        priorityEnabled: _priority,
      ),
    );
    if (!mounted) return;
    toastFailure(context, vm.saveSettings.result);
    if (vm.saveSettings.completed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.of(context).text('Settings saved.'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final strings = AppStrings.of(context);
    final locked = vm.suspended;
    final real = widget.place.avgServiceMinutes;

    return ListenableBuilder(
      listenable: vm.saveSettings,
      builder: (context, _) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.queueLessColors.surfaceRaised,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.queueLessColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.text('Queue settings'),
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Text(
              strings.text('Average service time'),
              style: TextStyle(color: context.queueLessColors.muted),
            ),
            Row(
              children: [
                IconButton(
                  tooltip: strings.text('Less time'),
                  onPressed: (!locked && _minutes > 1)
                      ? () => setState(() => _minutes--)
                      : null,
                  icon: Icon(Icons.remove_circle_outline),
                ),
                Expanded(
                  child: Text(
                    strings
                        .text('{minutes} min per person')
                        .replaceAll('{minutes}', '$_minutes'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: strings.text('More time'),
                  onPressed:
                      (!locked && _minutes < QueueRules.maxServiceMinutes)
                      ? () => setState(() => _minutes++)
                      : null,
                  icon: Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            if (real != null)
              Text(
                strings
                    .text(
                      'Real average today: {minutes} min. Used for the wait estimate customers see.',
                    )
                    .replaceAll('{minutes}', '$real'),
                style: TextStyle(
                  color: context.queueLessColors.muted,
                  fontSize: 13,
                ),
              )
            else
              Text(
                strings.text('Used for the wait estimate customers see.'),
                style: TextStyle(
                  color: context.queueLessColors.muted,
                  fontSize: 13,
                ),
              ),
            const SizedBox(height: 16),
            AppTextField(
              label: strings.text('Maximum queue size (0 = no limit)'),
              controller: _max,
              keyboard: TextInputType.number,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                strings.text('Priority lane'),
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                strings.text(
                  'Senior citizens, persons with disabilities, and pregnant women are called first.',
                ),
              ),
              value: _priority,
              onChanged: locked ? null : (v) => setState(() => _priority = v),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: (locked || vm.saveSettings.running) ? null : _save,
              child: Text(
                vm.saveSettings.running
                    ? strings.text('Saving...')
                    : strings.text('Save settings'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
