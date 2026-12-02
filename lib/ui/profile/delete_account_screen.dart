import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/repositories/account_repository.dart';
import 'delete_account_view_model.dart';

class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => DeleteAccountViewModel(c.read<AccountRepository>()),
    child: const _View(),
  );
}

class _View extends StatefulWidget {
  const _View();

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final vm = context.read<DeleteAccountViewModel>();
    await vm.delete.execute((_password.text, _confirm.text));
    if (!mounted) return;
    if (vm.delete.completed) {
      // The login is gone, so go back to the first screen (Log in).
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<DeleteAccountViewModel>();
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.queueLessColors.background,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ListenableBuilder(
            listenable: vm.delete,
            builder: (context, _) {
              final r = vm.delete.result;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.text('Delete account'),
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    strings.text(
                      'This removes your profile and your login. It cannot be undone. If you are in a queue, your ticket is cancelled first.',
                    ),
                    style: TextStyle(height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  HintLine(
                    strings.text(
                      'Past queue records stay with an anonymous ID and a ticket number. They no longer point to a profile.',
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppTextField(
                    label: strings.text('Your password'),
                    controller: _password,
                    password: true,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: strings.text('Type DELETE to confirm'),
                    controller: _confirm,
                  ),
                  if (r is Failure<void>) ...[
                    const SizedBox(height: 16),
                    Text(
                      r.error.toString(),
                      style: TextStyle(
                        color: context.queueLessColors.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: context.queueLessColors.danger,
                    ),
                    onPressed: vm.delete.running ? null : _submit,
                    child: Text(
                      vm.delete.running
                          ? strings.text('Deleting...')
                          : strings.text('Delete my account'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(strings.text('Keep my account')),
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
