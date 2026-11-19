import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import 'auth_view_model.dart';
import 'sign_up_screen.dart';
import '../../core/app_info.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<AuthViewModel>();
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ListenableBuilder(
            listenable: vm.signIn,
            builder: (context, _) {
              final r = vm.signIn.result;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),
                  const Text('Welcome back',
                      style:
                          TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 24),
                  AppTextField(
                      label: 'Email',
                      controller: _email,
                      keyboard: TextInputType.emailAddress),
                  const SizedBox(height: 16),
                  AppTextField(
                      label: 'Password', controller: _pass, password: true),
                  if (r is Failure<void>) ...[
                    const SizedBox(height: 16),
                    Text(r.error.toString(),
                        style: const TextStyle(
                            color: AppColors.skippedFg,
                            fontWeight: FontWeight.w600)),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: vm.signIn.running
                        ? null
                        : () => vm.signIn
                            .execute((_email.text.trim(), _pass.text)),
                    child: Text(vm.signIn.running ? 'Logging in...' : 'Log in'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const ForgotPasswordScreen())),
                    child: const Text('Forgot password?'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SignUpScreen())),
                    child: const Text('Create an account'),
                  ),
                  const SizedBox(height: 16),
                  HintLine(
                      'Business owner? Contact the QueueLess developer (${AppInfo.developerContact}) to get a business account.'),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}