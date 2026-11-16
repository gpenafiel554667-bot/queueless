import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import 'auth_view_model.dart';
import '../../core/app_info.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _agree = false;
  String? _localError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final vm = context.read<AuthViewModel>();
    if (_name.text.trim().isEmpty) {
      setState(() => _localError = 'Please enter your name.');
      return;
    }
    setState(() => _localError = null);
    await vm.signUp.execute((_name.text.trim(), _email.text.trim(), _pass.text));
    if (!mounted) return;
    if (vm.signUp.completed) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<AuthViewModel>();
    return Scaffold(
      appBar: AppBar(
          backgroundColor: AppColors.bg, surfaceTintColor: Colors.transparent),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ListenableBuilder(
            listenable: vm.signUp,
            builder: (context, _) {
              final r = vm.signUp.result;
              final error =
                  _localError ?? (r is Failure<void> ? r.error.toString() : null);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Create account',
                      style:
                          TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  HintLine(
                      'This is for customers. Business owners: contact the developer (${AppInfo.developerContact}).'),
                  const SizedBox(height: 24),
                  AppTextField(label: 'Full name', controller: _name),
                  const SizedBox(height: 16),
                  AppTextField(
                      label: 'Email',
                      controller: _email,
                      keyboard: TextInputType.emailAddress),
                  const SizedBox(height: 16),
                  AppTextField(
                      label: 'Password (6+ characters)',
                      controller: _pass,
                      password: true),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _agree,
                    onChanged: (v) => setState(() => _agree = v ?? false),
                    title: const Text(
                      'I agree to the Privacy Policy. QueueLess keeps only my name, email, and queue records (RA 10173).',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(error,
                        style: const TextStyle(
                            color: AppColors.skippedFg,
                            fontWeight: FontWeight.w600)),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed:
                        (_agree && !vm.signUp.running) ? _submit : null,
                    child: Text(vm.signUp.running
                        ? 'Creating...'
                        : 'Create account'),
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