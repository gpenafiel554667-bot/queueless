import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_info.dart';
import '../../core/app_strings.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/motion.dart';
import '../shared/language_menu_button.dart';
import 'auth_view_model.dart';
import 'forgot_password_screen.dart';
import 'guest_access_button.dart';
import 'sign_up_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _passFocus = FocusNode();
  String? _localError;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  void _submit() {
    final vm = context.read<AuthViewModel>();
    final strings = AppStrings.of(context);
    if (vm.signIn.running) return;
    final email = _email.text.trim();
    String? problem;
    if (email.isEmpty) {
      problem = strings.text('Enter your email.');
    } else if (_pass.text.isEmpty) {
      problem = strings.text('Enter your password.');
    }
    setState(() => _localError = problem);
    if (problem != null) return;
    FocusScope.of(context).unfocus();
    vm.signIn.execute((email, _pass.text));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<AuthViewModel>();
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(actions: const [LanguageMenuButton()]),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: ListenableBuilder(
                listenable: vm.signIn,
                builder: (context, _) {
                  final r = vm.signIn.result;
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
                              AppLogo(size: 72),
                              SizedBox(height: 20),
                              Text(
                                strings.text('Welcome back'),
                                textAlign: TextAlign.center,
                                style: AppText.title,
                              ),
                              SizedBox(height: 8),
                              Text(
                                strings.text(
                                  'Log in to see your queue and your turn.',
                                ),
                                textAlign: TextAlign.center,
                                style: AppText.subtitle,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 80),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppTextField(
                                label: strings.text('Email'),
                                controller: _email,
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
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                onSubmitted: (_) => _submit(),
                              ),
                            ],
                          ),
                        ),
                        AppLink(
                          strings.text('Forgot password?'),
                          alignment: Alignment.centerRight,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ForgotPasswordScreen(),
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
                        const SizedBox(height: 8),
                        PrimaryButton(
                          label: strings.text('Log in'),
                          loadingLabel: strings.text('Logging in…'),
                          loading: vm.signIn.running,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 24),
                        OrDivider(strings.text('New to QueueLess?')),
                        const SizedBox(height: 16),
                        SecondaryButton(
                          label: strings.text('Create an account'),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const SignUpScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const GuestAccessButton(),
                        const SizedBox(height: 24),
                        HintLine(
                          strings
                              .text(
                                'Business owner? Contact the QueueLess developer ({contact}) to get a business account.',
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
