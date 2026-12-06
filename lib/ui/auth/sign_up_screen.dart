import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_info.dart';
import '../../core/app_strings.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/motion.dart';
import '../shared/language_menu_button.dart';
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
    final strings = AppStrings.of(context);
    if (vm.signUp.running) return;
    final name = _name.text.trim();
    final email = _email.text.trim();

    String? problem;
    if (name.isEmpty) {
      problem = strings.text('Enter your full name.');
    } else if (email.isEmpty) {
      problem = strings.text('Enter your email.');
    } else if (_pass.text.length < 6) {
      problem = strings.text('Use at least 6 characters for the password.');
    } else if (!_agree) {
      problem = strings.text('Please agree to the privacy notice to continue.');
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
    final strings = AppStrings.of(context);
    final isLinkingGuest = vm.user?.isAnonymous == true;
    return Scaffold(
      appBar: AppBar(actions: const [LanguageMenuButton()]),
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
                        FadeSlideIn(
                          child: Column(
                            children: [
                              Text(
                                strings.text('Create your account'),
                                textAlign: TextAlign.center,
                                style: AppText.title,
                              ),
                              SizedBox(height: 8),
                              Text(
                                strings.text(
                                  isLinkingGuest
                                      ? 'Your current queue will stay with this account.'
                                      : 'It takes less than a minute.',
                                ),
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
                                label: strings.text('Full name'),
                                controller: _name,
                                textInputAction: TextInputAction.next,
                                textCapitalization: TextCapitalization.words,
                                autofillHints: const [AutofillHints.name],
                                onSubmitted: (_) => _emailFocus.requestFocus(),
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                label: strings.text('Email'),
                                controller: _email,
                                focusNode: _emailFocus,
                                keyboard: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                onSubmitted: (_) => _passFocus.requestFocus(),
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                label: strings.text('Password'),
                                controller: _pass,
                                focusNode: _passFocus,
                                password: true,
                                helper: strings.text('At least 6 characters'),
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
                          title: Text(
                            strings.text(
                              'I agree to the privacy notice. QueueLess keeps only my name, email, and queue records (RA 10173).',
                            ),
                            style: TextStyle(fontSize: 14, height: 1.35),
                          ),
                        ),
                        AppLink(
                          strings.text('Read the privacy notice'),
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
                          label: strings.text('Create account'),
                          loadingLabel: strings.text('Creating your account…'),
                          loading: vm.signUp.running,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              strings.text('Already have an account?'),
                              style: AppText.caption,
                            ),
                            AppLink(
                              strings.text('Log in'),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        HintLine(
                          strings
                              .text(
                                'This is for customers. Business owners: contact the developer ({contact}).',
                              )
                              .replaceAll(
                                '{contact}',
                                AppInfo.developerContact,
                              ),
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
