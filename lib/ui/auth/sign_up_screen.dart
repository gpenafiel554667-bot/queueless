import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_info.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/motion.dart';
import 'auth_view_model.dart';
import 'privacy_notice_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _emailFocus = FocusNode();
  final _passFocus = FocusNode();
  bool _agree = false;
  String? _localError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _emailFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final vm = context.read<AuthViewModel>();
    if (vm.signUp.running) return;
    final name = _name.text.trim();
    final email = _email.text.trim();

    String? problem;
    if (name.isEmpty) {
      problem = 'Enter your full name.';
    } else if (email.isEmpty) {
      problem = 'Enter your email.';
    } else if (_pass.text.length < 6) {
      problem = 'Use at least 6 characters for the password.';
    } else if (!_agree) {
      problem = 'Please agree to the privacy notice to continue.';
    }
    setState(() => _localError = problem);
    if (problem != null) return;

    FocusScope.of(context).unfocus();
    await vm.signUp.execute((name, email, _pass.text));
    if (!mounted) return;
    if (vm.signUp.completed) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<AuthViewModel>();
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: ListenableBuilder(
                listenable: vm.signUp,
                builder: (context, _) {
                  final r = vm.signUp.result;
                  final error =
                      _localError ??
                      (r is Failure<void> ? r.error.toString() : null);
                  return AutofillGroup(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const FadeSlideIn(
                          child: Column(
                            children: [
                              Text(
                                'Create your account',
                                textAlign: TextAlign.center,
                                style: AppText.title,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'It takes less than a minute.',
                                textAlign: TextAlign.center,
                                style: AppText.subtitle,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 80),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppTextField(
                                label: 'Full name',
                                controller: _name,
                                textInputAction: TextInputAction.next,
                                textCapitalization: TextCapitalization.words,
                                autofillHints: const [AutofillHints.name],
                                onSubmitted: (_) => _emailFocus.requestFocus(),
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                label: 'Email',
                                controller: _email,
                                focusNode: _emailFocus,
                                keyboard: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                onSubmitted: (_) => _passFocus.requestFocus(),
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                label: 'Password',
                                controller: _pass,
                                focusNode: _passFocus,
                                password: true,
                                helper: 'At least 6 characters',
                                textInputAction: TextInputAction.done,
                                autofillHints: const [
                                  AutofillHints.newPassword,
                                ],
                                onSubmitted: (_) => _submit(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: _agree,
                          onChanged: (v) => setState(() => _agree = v ?? false),
                          title: const Text(
                            'I agree to the privacy notice. QueueLess keeps only my name, email, and queue records (RA 10173).',
                            style: TextStyle(fontSize: 14, height: 1.35),
                          ),
                        ),
                        AppLink(
                          'Read the privacy notice',
                          alignment: Alignment.centerLeft,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const PrivacyNoticeScreen(),
                            ),
                          ),
                        ),
                        AnimatedSize(
                          duration: motionDuration(
                            context,
                            const Duration(milliseconds: 200),
                          ),
                          alignment: Alignment.topCenter,
                          child: error == null
                              ? const SizedBox(width: double.infinity)
                              : Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: ErrorBanner(error),
                                ),
                        ),
                        PrimaryButton(
                          label: 'Create account',
                          loadingLabel: 'Creating your account…',
                          loading: vm.signUp.running,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Already have an account?',
                              style: AppText.caption,
                            ),
                            AppLink(
                              'Log in',
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        HintLine(
                          'This is for customers. Business owners: contact the developer (${AppInfo.developerContact}).',
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
