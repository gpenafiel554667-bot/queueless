import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/business.dart';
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
  String _type = NewBusiness.types[1];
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
      _type = NewBusiness.types[1];
      _agree = false;
    });
  }

  Future<void> _submit() async {
    final vm = context.read<SuperAdminViewModel>();

    if (_existing) {
      await vm.addPlace.execute(NewPlaceForOwner(
        ownerUid: _ownerId ?? '',
        name: _name.text,
        address: _address.text,
        type: _type,
      ));
      if (!mounted) return;
      if (vm.addPlace.result is Ok<void>) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Place added to the owner.')));
        vm.addPlace.clearResult();
        _clear();
      }
      return;
    }

    await vm.createBusiness.execute(NewBusiness(
      placeName: _name.text,
      address: _address.text,
      type: _type,
      ownerName: _ownerName.text,
      ownerEmail: _ownerEmail.text,
      agreedToTerms: _agree,
    ));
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
          title: const Text('Account created'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${c.placeName} is ready.'),
              const SizedBox(height: 12),
              const Text('Login email',
                  style: TextStyle(color: AppColors.muted)),
              SelectableText(c.ownerEmail,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('Temporary password',
                  style: TextStyle(color: AppColors.muted)),
              SelectableText(c.tempPassword,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 18)),
              const SizedBox(height: 12),
              Text(c.emailSent
                  ? 'A reset email was also sent, so the owner can choose a new password. It may be in the spam folder.'
                  : 'The reset email could not be sent. Give the password to the owner directly.'),
              const SizedBox(height: 8),
              const Text('Copy the password now. It is not shown again.',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Clipboard.setData(ClipboardData(text: c.tempPassword)),
              child: const Text('Copy password'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Done'),
            ),
          ],
        ),
      );

  Widget _chips(List<String> values, String selected, void Function(String) on) =>
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final t in values)
          ChoiceChip(
            label: Text(t),
            selected: selected == t,
            showCheckmark: false,
            selectedColor: AppColors.blue,
            backgroundColor: const Color(0xFFE8EBF1),
            labelStyle: TextStyle(
              color: selected == t ? Colors.white : AppColors.doneFg,
              fontWeight: FontWeight.w700,
            ),
            side: BorderSide.none,
            shape: const StadiumBorder(),
            onSelected: (_) => on(t),
          ),
      ]);

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuperAdminViewModel>();
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ListenableBuilder(
            listenable: Listenable.merge([vm.createBusiness, vm.addPlace]),
            builder: (context, _) {
              final running =
                  vm.createBusiness.running || vm.addPlace.running;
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
                  const Text('Add business',
                      style: TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('New owner')),
                      ButtonSegment(value: true, label: Text('Existing owner')),
                    ],
                    selected: {_existing},
                    onSelectionChanged: (s) =>
                        setState(() => _existing = s.first),
                  ),
                  const SizedBox(height: 24),
                  if (_existing) ...[
                    const Text('Owner',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    if (vm.owners.isEmpty)
                      const HintLine(
                          'No owner accounts yet. Create a new owner first.')
                    else
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        for (final o in vm.owners)
                          ChoiceChip(
                            label: Text(o.displayName.isEmpty
                                ? o.email
                                : o.displayName),
                            selected: _ownerId == o.uid,
                            showCheckmark: false,
                            selectedColor: AppColors.blue,
                            backgroundColor: const Color(0xFFE8EBF1),
                            labelStyle: TextStyle(
                              color: _ownerId == o.uid
                                  ? Colors.white
                                  : AppColors.doneFg,
                              fontWeight: FontWeight.w700,
                            ),
                            side: BorderSide.none,
                            shape: const StadiumBorder(),
                            onSelected: (_) =>
                                setState(() => _ownerId = o.uid),
                          ),
                      ]),
                    const SizedBox(height: 12),
                    const HintLine(
                        'The owner already accepted the Terms. This only adds another place to their account.'),
                    const SizedBox(height: 24),
                  ],
                  const Text('Business',
                      style: TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  AppTextField(label: 'Business name', controller: _name),
                  const SizedBox(height: 16),
                  AppTextField(
                      label: 'Address (street, barangay, Davao City)',
                      controller: _address),
                  const SizedBox(height: 16),
                  _chips(NewBusiness.types, _type,
                      (t) => setState(() => _type = t)),
                  if (!_existing) ...[
                    const SizedBox(height: 24),
                    const Text('Owner account',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    AppTextField(
                        label: 'Owner full name', controller: _ownerName),
                    const SizedBox(height: 16),
                    AppTextField(
                        label: 'Owner email',
                        controller: _ownerEmail,
                        keyboard: TextInputType.emailAddress),
                    const SizedBox(height: 12),
                    const HintLine(
                        'A temporary password is created and shown once after you save.'),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _agree,
                      onChanged: (v) => setState(() => _agree = v ?? false),
                      title: const Text(
                        'The business owner has read and agreed to the Terms and Conditions.',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) =>
                                  const TermsScreen(showBack: true))),
                      child: const Text('Read the Terms and Conditions'),
                    ),
                  ],
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(error,
                        style: const TextStyle(
                            color: AppColors.skippedFg,
                            fontWeight: FontWeight.w600)),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: running ? null : _submit,
                    child: Text(running
                        ? 'Saving...'
                        : _existing
                            ? 'Add place to owner'
                            : 'Create business account'),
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