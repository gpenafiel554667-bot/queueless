import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_info.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/motion.dart';
import 'auth_view_model.dart';
import 'forgot_password_screen.dart';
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
    if (vm.signIn.running) return;
    final email = _email.text.trim();
    String? problem;
    if (email.isEmpty) {
      problem = 'Enter your email.';
    } else if (_pass.text.isEmpty) {
      problem = 'Enter your password.';
    }
    setState(() => _localError = problem);
    if (problem != null) return;
    FocusScope.of(context).unfocus();
    vm.signIn.execute((email, _pass.text));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<AuthViewModel>();
    return Scaffold(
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
                        const FadeSlideIn(
                          child: Column(
                            children: [
                              AppLogo(size: 72),
                              SizedBox(height: 20),
                              Text(
                                'Welcome back',
                                textAlign: TextAlign.center,
                                style: AppText.title,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Log in to see your queue and your turn.',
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
                                label: 'Email',
                                controller: _email,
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
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                onSubmitted: (_) => _submit(),
                              ),
                            ],
                          ),
                        ),
                        AppLink(
                          'Forgot password?',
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
                          label: 'Log in',
                          loadingLabel: 'Logging in…',
                          loading: vm.signIn.running,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 24),
                        const OrDivider('New to QueueLess?'),
                        const SizedBox(height: 16),
                        SecondaryButton(
                          label: 'Create an account',
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const SignUpScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        HintLine(
                          'Business owner? Contact the QueueLess developer (${AppInfo.developerContact}) to get a business account.',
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
