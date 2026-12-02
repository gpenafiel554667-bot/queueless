import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/result.dart';
import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/business.dart';
import '../../domain/business_types.dart';
import 'business_type_picker.dart';
import 'super_admin_view_model.dart';
import 'terms_screen.dart';

class AddBusinessScreen extends StatefulWidget {
  const AddBusinessScreen({super.key});

  @override
  State<AddBusinessScreen> createState() => _AddBusinessScreenState();
}

class _AddBusinessScreenState extends State<AddBusinessScreen> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _ownerName = TextEditingController();
  final _ownerEmail = TextEditingController();
  String _type = BusinessTypes.defaultType;
  int _pickerKey = 0;
  bool _agree = false;
  bool _existing = false;
  String? _ownerId;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _ownerName.dispose();
    _ownerEmail.dispose();
    super.dispose();
  }

  void _clear() {
    _name.clear();
    _address.clear();
    _ownerName.clear();
    _ownerEmail.clear();
    setState(() {
      _type = BusinessTypes.defaultType;
      _pickerKey++;
      _agree = false;
    });
  }

  Future<void> _submit() async {
    final vm = context.read<SuperAdminViewModel>();
    final strings = AppStrings.of(context);

    if (_existing) {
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
      return;
    }

    await vm.createBusiness.execute(
      NewBusiness(
        placeName: _name.text,
        address: _address.text,
        type: _type,
        ownerName: _ownerName.text,
        ownerEmail: _ownerEmail.text,
        agreedToTerms: _agree,
      ),
    );
    if (!mounted) return;
    final r = vm.createBusiness.result;
    if (r is Ok<BusinessCreated>) {
      await _showCredentials(r.value);
      if (mounted) {
        vm.createBusiness.clearResult();
        _clear();
      }
    }
  }

  Future<void> _showCredentials(BusinessCreated c) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      title: Text(AppStrings.of(ctx).text('Account created')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.of(ctx)
                .text('{place} is ready.')
                .replaceAll('{place}', c.placeName),
          ),
          const SizedBox(height: 12),
          Text(
            AppStrings.of(ctx).text('Login email'),
            style: TextStyle(color: context.queueLessColors.muted),
          ),
          SelectableText(
            c.ownerEmail,
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.of(ctx).text('Temporary password'),
            style: TextStyle(color: context.queueLessColors.muted),
          ),
          SelectableText(
            c.tempPassword,
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
          const SizedBox(height: 12),
          Text(
            c.emailSent
                ? AppStrings.of(ctx).text(
                    'A reset email was also sent, so the owner can choose a new password. It may be in the spam folder.',
                  )
                : AppStrings.of(ctx).text(
                    'The reset email could not be sent. Give the password to the owner directly.',
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.of(ctx)
                .text('Copy the password now. It is not shown again.'),
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Clipboard.setData(ClipboardData(text: c.tempPassword)),
          child: Text(AppStrings.of(ctx).text('Copy password')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(AppStrings.of(ctx).text('Done')),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuperAdminViewModel>();
    final strings = AppStrings.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ListenableBuilder(
            listenable: Listenable.merge([vm.createBusiness, vm.addPlace]),
            builder: (context, _) {
              final running = vm.createBusiness.running || vm.addPlace.running;
              String? error;
              final r1 = vm.createBusiness.result;
              final r2 = vm.addPlace.result;
              if (!_existing && r1 is Failure<BusinessCreated>) {
                error = r1.error.toString();
              }
              if (_existing && r2 is Failure<void>) {
                error = r2.error.toString();
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.text('Add business'),
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                        value: false,
                        label: Text(strings.text('New owner')),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text(strings.text('Existing owner')),
                      ),
                    ],
                    selected: {_existing},
                    onSelectionChanged: (s) =>
                        setState(() => _existing = s.first),
                  ),
                  const SizedBox(height: 24),
                  if (_existing) ...[
                    Text(
                      strings.text('Owner'),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (vm.owners.isEmpty)
                      HintLine(
                        strings.text(
                          'No owner accounts yet. Create a new owner first.',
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
                              onSelected: (_) =>
                                  setState(() => _ownerId = o.uid),
                            ),
                        ],
                      ),
                    const SizedBox(height: 12),
                    HintLine(
                      strings.text(
                        'The owner already accepted the Terms. This only adds another place to their account.',
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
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
                  if (!_existing) ...[
                    const SizedBox(height: 24),
                    Text(
                      strings.text('Owner account'),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: strings.text('Owner full name'),
                      controller: _ownerName,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: strings.text('Owner email'),
                      controller: _ownerEmail,
                      keyboard: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    HintLine(
                      strings.text(
                        'A temporary password is created and shown once after you save.',
                      ),
                    ),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _agree,
                      onChanged: (v) => setState(() => _agree = v ?? false),
                      title: Text(
                        strings.text(
                          'The business owner has read and agreed to the Terms and Conditions.',
                        ),
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TermsScreen(showBack: true),
                        ),
                      ),
                      child: Text(
                        strings.text('Read the Terms and Conditions'),
                      ),
                    ),
                  ],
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
                          : _existing
                          ? strings.text('Add place to owner')
                          : strings.text('Create business account'),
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
