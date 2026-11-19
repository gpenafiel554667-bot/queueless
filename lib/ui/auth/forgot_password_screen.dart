import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/repositories/account_repository.dart';
import 'forgot_password_view_model.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (c) => ForgotPasswordViewModel(c.read<AccountRepository>()),
        child: const _View(),
      );
}

class _View extends StatefulWidget {
  const _View();

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<ForgotPasswordViewModel>();
    return Scaffold(
      appBar: AppBar(
          backgroundColor: AppColors.bg, surfaceTintColor: Colors.transparent),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ListenableBuilder(
            listenable: vm.send,
            builder: (context, _) {
              final r = vm.send.result;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Reset password',
                      style:
                          TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  const Text('Enter your email and we will send a reset link.',
                      style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 24),
                  AppTextField(
                      label: 'Email',
                      controller: _email,
                      keyboard: TextInputType.emailAddress),
                  if (r is Failure<void>) ...[
                    const SizedBox(height: 16),
                    Text(r.error.toString(),
                        style: const TextStyle(
                            color: AppColors.skippedFg,
                            fontWeight: FontWeight.w600)),
                  ],
                  if (vm.send.completed) ...[
                    const SizedBox(height: 16),
                    const HintLine(
                        'If an account exists for that email, a reset link was sent. Check your spam folder too.'),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: vm.send.running
                        ? null
                        : () => vm.send.execute(_email.text),
                    child: Text(vm.send.running ? 'Sending...' : 'Send reset link'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Back to log in'),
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