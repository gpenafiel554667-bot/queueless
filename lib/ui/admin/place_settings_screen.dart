import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../auth/auth_view_model.dart';
import 'admin_helpers.dart';
import 'admin_view_model.dart';
import 'place_selector.dart';

class PlaceSettingsScreen extends StatelessWidget {
  const PlaceSettingsScreen({super.key});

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
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE3E7EF)),
                      ),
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
                        onChanged: vm.setOpen.running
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
                    const HintLine(
                        'Closing a place does not remove people already in line.'),
                  ],
                ]),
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