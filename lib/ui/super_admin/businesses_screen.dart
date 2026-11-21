import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/business.dart';
import '../../data/models/place.dart';
import '../admin/admin_helpers.dart';
import '../admin/admin_tab_state.dart';
import '../auth/auth_view_model.dart';
import 'super_admin_view_model.dart';

class BusinessesScreen extends StatelessWidget {
  const BusinessesScreen({super.key});

  Future<void> _edit(
      BuildContext context, SuperAdminViewModel vm, Place p) async {
    final edit = await showDialog<PlaceEdit>(
        context: context, builder: (_) => _EditPlaceDialog(place: p));
    if (edit == null || !context.mounted) return;
    await vm.editPlace.execute(edit);
    if (context.mounted) toastFailure(context, vm.editPlace.result);
  }

  Future<void> _toggle(
      BuildContext context, SuperAdminViewModel vm, Place p) async {
    if (!p.suspended) {
      final ok = await confirmDialog(context,
          title: 'Suspend ${p.name}?',
          message:
              'Customers cannot join and the owner cannot process the queue until you reactivate it. People already in line stay.',
          action: 'Suspend');
      if (!ok || !context.mounted) return;
    }
    await vm.setSuspended.execute((p.id, !p.suspended));
    if (context.mounted) toastFailure(context, vm.setSuspended.result);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuperAdminViewModel>();
    final auth = context.watch<AuthViewModel>();

    Widget body;
    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(title: 'Something went wrong', message: vm.error!);
    } else if (vm.places.isEmpty) {
      body = Column(children: [
        const Expanded(
          child: EmptyState(
              title: 'No businesses yet',
              message: 'Add the first business and its owner account.'),
        ),
        FilledButton(
          onPressed: () => context.read<AdminTabState>().go(1),
          child: const Text('Add business'),
        ),
      ]);
    } else {
      body = ListView.separated(
        itemCount: vm.places.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final p = vm.places[i];
          final owners = vm.ownersOf(p.id);
          return Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE3E7EF)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(p.name,
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 8),
                        if (p.suspended)
                          const StatusTag('Suspended', AppColors.skippedBg,
                              AppColors.skippedFg)
                        else
                          StatusTag(
                            p.isOpen ? 'Open' : 'Closed',
                            p.isOpen
                                ? const Color(0xFFE0E8FF)
                                : AppColors.doneBg,
                            p.isOpen
                                ? const Color(0xFF1B3FCC)
                                : AppColors.doneFg,
                          ),
                      ]),
                      const SizedBox(height: 4),
                      Text('${p.address} - ${p.type}',
                          style: const TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 8),
                      Text(
                        owners.isEmpty
                            ? 'No owner account yet'
                            : 'Owner: ${owners.map((o) => '${o.displayName} (${o.email})').join(', ')}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'More',
                  onSelected: (v) {
                    if (v == 'edit') _edit(context, vm, p);
                    if (v == 'suspend') _toggle(context, vm, p);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                        value: 'edit', child: Text('Edit details')),
                    PopupMenuItem(
                        value: 'suspend',
                        child: Text(p.suspended ? 'Reactivate' : 'Suspend')),
                  ],
                ),
              ],
            ),
          );
        },
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                const Expanded(
                  child: Text('Businesses',
                      style: TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w700)),
                ),
                IconButton(
                  tooltip: 'Log out',
                  onPressed: auth.signOut,
                  icon: const Icon(Icons.logout),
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

class _EditPlaceDialog extends StatefulWidget {
  const _EditPlaceDialog({required this.place});
  final Place place;

  @override
  State<_EditPlaceDialog> createState() => _EditPlaceDialogState();
}

class _EditPlaceDialogState extends State<_EditPlaceDialog> {
  late final _name = TextEditingController(text: widget.place.name);
  late final _address = TextEditingController(text: widget.place.address);
  late String _type = widget.place.type;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        scrollable: true,
        title: const Text('Edit business'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(label: 'Business name', controller: _name),
            const SizedBox(height: 16),
            AppTextField(label: 'Address', controller: _address),
            const SizedBox(height: 16),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final t in NewBusiness.types)
                ChoiceChip(
                  label: Text(t),
                  selected: _type == t,
                  showCheckmark: false,
                  selectedColor: AppColors.blue,
                  backgroundColor: const Color(0xFFE8EBF1),
                  labelStyle: TextStyle(
                    color: _type == t ? Colors.white : AppColors.doneFg,
                    fontWeight: FontWeight.w700,
                  ),
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  onSelected: (_) => setState(() => _type = t),
                ),
            ]),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(
                context,
                PlaceEdit(
                  placeId: widget.place.id,
                  name: _name.text,
                  address: _address.text,
                  type: _type,
                )),
            child: const Text('Save'),
          ),
        ],
      );
}