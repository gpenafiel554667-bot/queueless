import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_info.dart';
import '../../core/app_strings.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/business_application.dart';
import '../super_admin/terms_screen.dart';
import 'business_application_view_model.dart';

class BusinessApplicationScreen extends StatefulWidget {
  const BusinessApplicationScreen({super.key});

  @override
  State<BusinessApplicationScreen> createState() =>
      _BusinessApplicationScreenState();
}

class _BusinessApplicationScreenState extends State<BusinessApplicationScreen> {
  final _ownerName = TextEditingController();
  final _phone = TextEditingController();
  final _businessName = TextEditingController();
  final _address = TextEditingController();
  final _type = TextEditingController();
  final _publicPage = TextEditingController();
  bool _agree = false;

  @override
  void dispose() {
    _ownerName.dispose();
    _phone.dispose();
    _businessName.dispose();
    _address.dispose();
    _type.dispose();
    _publicPage.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final vm = context.read<BusinessApplicationViewModel>();
    if (vm.submit.running) return;
    FocusScope.of(context).unfocus();
    await vm.submit.execute(
      NewBusinessApplication(
        ownerName: _ownerName.text,
        contactNumber: _phone.text,
        placeName: _businessName.text,
        address: _address.text,
        type: _type.text,
        publicPage: _publicPage.text,
        agreedToTerms: _agree,
      ),
    );
    if (!mounted) return;
    if (vm.submit.completed) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.of(context).text(
              'Application sent. The super admin will review your business details.',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final vm = context.read<BusinessApplicationViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(strings.text('Business application'))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  strings.text('Apply to manage a business'),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  strings.text(
                    'Use your own QueueLess account. The super admin will review these details before giving your account admin access.',
                  ),
                  style: TextStyle(color: context.queueLessColors.muted),
                ),
                const SizedBox(height: 20),
                AppTextField(
                  label: strings.text('Owner full name'),
                  controller: _ownerName,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: strings.text('Business contact number'),
                  controller: _phone,
                  keyboard: TextInputType.phone,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: strings.text('Business name'),
                  controller: _businessName,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: strings.text('Address in Davao City'),
                  controller: _address,
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: strings.text('Type of business'),
                  controller: _type,
                  helper: strings.text('For example: Clinic or Barbershop'),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: strings.text('Public business page (optional)'),
                  controller: _publicPage,
                  keyboard: TextInputType.url,
                  helper: strings.text(
                    'A website or public social page helps with review.',
                  ),
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _agree,
                  onChanged: (value) => setState(() => _agree = value ?? false),
                  title: Text(
                    strings.text(
                      'I accept the QueueLess business Terms and Conditions.',
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const TermsScreen(showBack: true),
                      ),
                    ),
                    child: Text(strings.text('Read the Terms and Conditions')),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  strings.text(
                    'Do not submit passwords, government ID numbers, or private documents here. A public business page and contact number are enough for the review.',
                  ),
                  style: TextStyle(
                    color: context.queueLessColors.muted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                ListenableBuilder(
                  listenable: vm.submit,
                  builder: (context, _) {
                    final result = vm.submit.result;
                    final error = result is Failure<void>
                        ? result.error.toString()
                        : null;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (error != null) ...[
                          ErrorBanner(error),
                          const SizedBox(height: 12),
                        ],
                        FilledButton(
                          onPressed: vm.submit.running ? null : _submit,
                          child: Text(
                            vm.submit.running
                                ? strings.text('Sending application…')
                                : strings.text('Submit for review'),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  strings
                      .text('Terms version {version}')
                      .replaceAll('{version}', AppInfo.termsVersion),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.queueLessColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
