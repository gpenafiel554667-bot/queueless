import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/place.dart';
import '../../data/models/place_settings.dart';
import '../../domain/queue_rules.dart';
import '../auth/auth_view_model.dart';
import 'admin_helpers.dart';
import 'admin_view_model.dart';
import 'place_selector.dart';
import '../support/report_screen.dart';

class PlaceSettingsScreen extends StatelessWidget {
  const PlaceSettingsScreen({super.key});

  BoxDecoration get _card => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3E7EF)),
      );

  Future<void> _closeDay(BuildContext context, AdminViewModel vm) async {
    final ok = await confirmDialog(context,
        title: 'Close the day?',
        message:
            'Everyone still in line (${vm.waitingCount} waiting) is removed, the place closes, and tomorrow starts fresh.',
        action: 'Close day');
    if (!ok || !context.mounted) return;
    await vm.closeDay.execute();
    if (!context.mounted) return;
    toastFailure(context, vm.closeDay.result);
    if (vm.closeDay.completed) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Day closed. Tomorrow starts fresh.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    final auth = context.watch<AuthViewModel>();
    final place = vm.place;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Place Settings',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(children: [
                  const PlaceSelector(),
                  const SizedBox(height: 16),
                  if (place != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: _card,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(place.name,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text('${place.address} - ${place.type}',
                              style: const TextStyle(color: AppColors.muted)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (vm.suspended) ...[
                      const HintLine(
                          'This business is suspended by the developer. Settings are locked.'),
                      const SizedBox(height: 16),
                    ],
                    ListenableBuilder(
                      listenable: vm.setOpen,
                      builder: (context, _) => SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Open for queueing',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(place.isOpen
                            ? 'Customers can join the queue.'
                            : 'Closed. Customers cannot join.'),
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
                        key: ValueKey(place.id), place: place, vm: vm),
                    const SizedBox(height: 16),
                    ListenableBuilder(
                      listenable: vm.closeDay,
                      builder: (context, _) => OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                          foregroundColor: AppColors.skippedFg,
                          side: const BorderSide(color: AppColors.skippedFg),
                        ),
                        onPressed: (vm.closeDay.running || vm.suspended)
                            ? null
                            : () => _closeDay(context, vm),
                        child: Text(vm.closeDay.running
                            ? 'Closing...'
                            : 'Close the day'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const HintLine(
                        'Closing the day removes everyone still in line and closes the place. Do it at the end of each day.'),
                  ],
                ]),
              ),
                            TextButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ReportScreen())),
                child: const Text('Report a problem'),
              ),
              Text('Signed in as ${auth.user?.email ?? ''}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56)),
                onPressed: auth.signOut,
                child: const Text('Log out'),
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
    await vm.saveSettings.execute(PlaceSettings(
      serviceMinutes: _minutes,
      maxQueue: maxQueue,
      priorityEnabled: _priority,
    ));
    if (!mounted) return;
    toastFailure(context, vm.saveSettings.result);
    if (vm.saveSettings.completed) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Settings saved.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final locked = vm.suspended;
    final real = widget.place.avgServiceMinutes;

    return ListenableBuilder(
      listenable: vm.saveSettings,
      builder: (context, _) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE3E7EF)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Queue settings',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            const Text('Average service time',
                style: TextStyle(color: AppColors.muted)),
            Row(children: [
              IconButton(
                tooltip: 'Less time',
                onPressed: (!locked && _minutes > 1)
                    ? () => setState(() => _minutes--)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Expanded(
                child: Text('$_minutes min per person',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              IconButton(
                tooltip: 'More time',
                onPressed: (!locked && _minutes < QueueRules.maxServiceMinutes)
                    ? () => setState(() => _minutes++)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ]),
            if (real != null)
              Text('Real average today: $real min. Used for the wait estimate customers see.',
                  style: const TextStyle(color: AppColors.muted, fontSize: 13))
            else
              const Text('Used for the wait estimate customers see.',
                  style: TextStyle(color: AppColors.muted, fontSize: 13)),
            const SizedBox(height: 16),
            AppTextField(
                label: 'Maximum queue size (0 = no limit)',
                controller: _max,
                keyboard: TextInputType.number),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Priority lane',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text(
                  'Senior citizens, persons with disabilities, and pregnant women are called first.'),
              value: _priority,
              onChanged: locked ? null : (v) => setState(() => _priority = v),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: (locked || vm.saveSettings.running) ? null : _save,
              child: Text(
                  vm.saveSettings.running ? 'Saving...' : 'Save settings'),
            ),
          ],
        ),
      ),
    );
  }
}