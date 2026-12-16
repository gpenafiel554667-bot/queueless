import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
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
import 'business_type_picker.dart';
import '../shared/place_photos_screen.dart';

class BusinessesScreen extends StatefulWidget {
  const BusinessesScreen({super.key});

  @override
  State<BusinessesScreen> createState() => _BusinessesScreenState();
}

class _BusinessesScreenState extends State<BusinessesScreen> {
  bool _showApplications = false;

  Future<void> _edit(
    BuildContext context,
    SuperAdminViewModel vm,
    Place p,
  ) async {
    final edit = await showDialog<PlaceEdit>(
      context: context,
      builder: (_) => _EditPlaceDialog(place: p),
    );
    if (edit == null || !context.mounted) return;
    await vm.editPlace.execute(edit);
    if (context.mounted) toastFailure(context, vm.editPlace.result);
  }

  Future<void> _toggle(
    BuildContext context,
    SuperAdminViewModel vm,
    Place p,
  ) async {
    final strings = AppStrings.of(context);
    if (!p.suspended) {
      final ok = await confirmDialog(
        context,
        title: strings.text('Suspend {place}?').replaceAll('{place}', p.name),
        message: strings.text(
          'Customers cannot join and the owner cannot process the queue until you reactivate it. People already in line stay.',
        ),
        action: strings.text('Suspend'),
      );
      if (!ok || !context.mounted) return;
    }
    await vm.setSuspended.execute((p.id, !p.suspended));
    if (context.mounted) toastFailure(context, vm.setSuspended.result);
  }

  Future<void> _review(
    BuildContext context,
    SuperAdminViewModel vm,
    String uid,
    bool approve,
  ) async {
    final strings = AppStrings.of(context);
    final confirmed = await confirmDialog(
      context,
      title: strings.text(
        approve ? 'Approve this business?' : 'Reject this application?',
      ),
      message: strings.text(
        approve
            ? 'Approval creates the business place and gives this account admin access.'
            : 'The applicant will not get admin access and can submit updated details later.',
      ),
      action: strings.text(approve ? 'Approve' : 'Reject'),
    );
    if (!confirmed || !context.mounted) return;
    await vm.reviewBusinessApplication.execute((uid, approve));
    if (context.mounted) {
      toastFailure(context, vm.reviewBusinessApplication.result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuperAdminViewModel>();
    final auth = context.watch<AuthViewModel>();
    final strings = AppStrings.of(context);

    Widget body;
    if (_showApplications && vm.applicationsLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_showApplications && vm.applicationError != null) {
      body = EmptyState(
        title: strings.text('Something went wrong'),
        message: vm.applicationError!,
      );
    } else if (_showApplications && vm.applications.isEmpty) {
      body = EmptyState(
        title: strings.text('No applications waiting'),
        message: strings.text('New business applications will appear here.'),
      );
    } else if (_showApplications) {
      body = ListView.separated(
        itemCount: vm.applications.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final application = vm.applications[i];
          return Container(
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
                  application.placeName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text('${application.type} · ${application.address}'),
                const SizedBox(height: 12),
                Text('${strings.text('Owner')}: ${application.ownerName}'),
                SelectableText(application.ownerEmail),
                Text(
                  '${strings.text('Contact')}: ${application.contactNumber}',
                ),
                if (application.publicPage.isNotEmpty)
                  SelectableText(application.publicPage),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () =>
                          _review(context, vm, application.uid, false),
                      child: Text(strings.text('Reject')),
                    ),
                    FilledButton(
                      onPressed: () =>
                          _review(context, vm, application.uid, true),
                      child: Text(strings.text('Approve business')),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    } else if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(
        title: strings.text('Something went wrong'),
        message: vm.error!,
      );
    } else if (vm.places.isEmpty) {
      body = Column(
        children: [
          Expanded(
            child: EmptyState(
              title: strings.text('No businesses yet'),
              message: strings.text(
                'Add the first business and its owner account.',
              ),
            ),
          ),
          FilledButton(
            onPressed: () => context.read<AdminTabState>().go(1),
            child: Text(strings.text('Add business')),
          ),
        ],
      );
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
              color: context.queueLessColors.surfaceRaised,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.queueLessColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.name,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (p.suspended)
                            StatusTag(
                              strings.text('Suspended'),
                              context.queueLessColors.dangerSoft,
                              context.queueLessColors.danger,
                            )
                          else
                            StatusTag(
                              strings.text(p.isOpen ? 'Open' : 'Closed'),
                              p.isOpen
                                  ? context.queueLessColors.primarySoft
                                  : context.queueLessColors.doneBackground,
                              p.isOpen
                                  ? context.queueLessColors.primaryDark
                                  : context.queueLessColors.doneForeground,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${p.address} - ${p.type}',
                        style: TextStyle(color: context.queueLessColors.muted),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        owners.isEmpty
                            ? strings.text('No owner account yet')
                            : strings
                                  .text('Owner: {owners}')
                                  .replaceAll(
                                    '{owners}',
                                    owners
                                        .map(
                                          (o) =>
                                              '${o.displayName} (${o.email})',
                                        )
                                        .join(', '),
                                  ),
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: strings.text('More'),
                  onSelected: (v) {
                    if (v == 'edit') _edit(context, vm, p);
                    if (v == 'photos') {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PlacePhotosScreen(placeId: p.id),
                        ),
                      );
                    }
                    if (v == 'suspend') _toggle(context, vm, p);
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(strings.text('Edit details')),
                    ),
                    PopupMenuItem(
                      value: 'photos',
                      child: Text(strings.text('Manage photos')),
                    ),
                    PopupMenuItem(
                      value: 'suspend',
                      child: Text(
                        strings.text(p.suspended ? 'Reactivate' : 'Suspend'),
                      ),
                    ),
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.text('Businesses'),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: strings.text('Log out'),
                    onPressed: auth.signOut,
                    icon: Icon(Icons.logout),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(strings.text('Businesses')),
                    icon: const Icon(Icons.storefront_outlined),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(
                      '${strings.text('Applications')} (${vm.applications.length})',
                    ),
                    icon: const Icon(Icons.assignment_outlined),
                  ),
                ],
                selected: {_showApplications},
                onSelectionChanged: (value) =>
                    setState(() => _showApplications = value.first),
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
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(strings.text('Edit business')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(label: strings.text('Business name'), controller: _name),
          const SizedBox(height: 16),
          AppTextField(label: strings.text('Address'), controller: _address),
          const SizedBox(height: 16),
          Text(
            strings.text('Type of business'),
            style: TextStyle(color: context.queueLessColors.muted),
          ),
          const SizedBox(height: 8),
          BusinessTypePicker(
            value: _type,
            onChanged: (t) => setState(() => _type = t),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.text('Cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(
            context,
            PlaceEdit(
              placeId: widget.place.id,
              name: _name.text,
              address: _address.text,
              type: _type,
            ),
          ),
          child: Text(strings.text('Save')),
        ),
      ],
    );
  }
}
