import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/business.dart';
import '../../domain/business_types.dart';
import 'business_type_picker.dart';
import 'super_admin_view_model.dart';

class AddBusinessScreen extends StatefulWidget {
  const AddBusinessScreen({super.key});

  @override
  State<AddBusinessScreen> createState() => _AddBusinessScreenState();
}

class _AddBusinessScreenState extends State<AddBusinessScreen> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  String _type = BusinessTypes.defaultType;
  int _pickerKey = 0;
  String? _ownerId;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  void _clear() {
    _name.clear();
    _address.clear();
    setState(() {
      _type = BusinessTypes.defaultType;
      _pickerKey++;
    });
  }

  Future<void> _submit() async {
    final vm = context.read<SuperAdminViewModel>();
    final strings = AppStrings.of(context);

    await vm.addPlace.execute(
      NewPlaceForOwner(
        ownerUid: _ownerId ?? '',
        name: _name.text,
        address: _address.text,
        type: _type,
      ),
    );
    if (!mounted) return;
    if (vm.addPlace.result is Ok<void>) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.text('Place added to the owner.'))),
      );
      vm.addPlace.clearResult();
      _clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuperAdminViewModel>();
    final strings = AppStrings.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ListenableBuilder(
            listenable: vm.addPlace,
            builder: (context, _) {
              final running = vm.addPlace.running;
              final r = vm.addPlace.result;
              final error = r is Failure<void> ? r.error.toString() : null;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.text('Add place to an owner'),
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    strings.text('Owner'),
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  if (vm.owners.isEmpty)
                    HintLine(
                      strings.text(
                        'No owner accounts yet. Approve a business application first.',
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final o in vm.owners)
                          ChoiceChip(
                            label: Text(
                              o.displayName.isEmpty ? o.email : o.displayName,
                            ),
                            selected: _ownerId == o.uid,
                            showCheckmark: false,
                            selectedColor: context.queueLessColors.primary,
                            backgroundColor:
                                context.queueLessColors.doneBackground,
                            labelStyle: TextStyle(
                              color: _ownerId == o.uid
                                  ? context.queueLessColors.onPrimary
                                  : context.queueLessColors.doneForeground,
                              fontWeight: FontWeight.w700,
                            ),
                            side: BorderSide.none,
                            shape: const StadiumBorder(),
                            onSelected: (_) => setState(() => _ownerId = o.uid),
                          ),
                      ],
                    ),
                  const SizedBox(height: 24),
                  Text(
                    strings.text('Business'),
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    label: strings.text('Business name'),
                    controller: _name,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: strings.text(
                      'Address (street, barangay, Davao City)',
                    ),
                    controller: _address,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    strings.text('Type of business'),
                    style: TextStyle(color: context.queueLessColors.muted),
                  ),
                  const SizedBox(height: 8),
                  BusinessTypePicker(
                    key: ValueKey(_pickerKey),
                    value: _type,
                    onChanged: (t) => setState(() => _type = t),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      error,
                      style: TextStyle(
                        color: context.queueLessColors.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: running ? null : _submit,
                    child: Text(
                      running
                          ? strings.text('Saving...')
                          : strings.text('Add place to owner'),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
