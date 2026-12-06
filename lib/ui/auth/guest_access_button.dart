import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/result.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_widgets.dart';
import 'auth_view_model.dart';
import 'privacy_notice_screen.dart';

class GuestAccessButton extends StatelessWidget {
  const GuestAccessButton({super.key, this.primary = false, this.beforeStart});

  final bool primary;
  final Future<void> Function()? beforeStart;

  Future<void> _start(BuildContext context, AuthViewModel auth) async {
    final accepted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const PrivacyNoticeScreen(showAcceptButton: true),
      ),
    );
    if (!context.mounted || accepted != true) return;
    await beforeStart?.call();
    await auth.continueAsGuest.execute();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthViewModel>();
    final strings = AppStrings.of(context);

    return ListenableBuilder(
      listenable: auth.continueAsGuest,
      builder: (context, _) {
        final command = auth.continueAsGuest;
        final failure = command.result;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (primary)
              PrimaryButton(
                label: strings.text('Continue as guest'),
                loadingLabel: strings.text('Starting guest session...'),
                loading: command.running,
                onPressed: () => _start(context, auth),
              )
            else
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: command.running ? null : () => _start(context, auth),
                icon: command.running
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.person_outline),
                label: Text(strings.text('Continue as guest')),
              ),
            if (failure is Failure<void>) ...[
              const SizedBox(height: 12),
              ErrorBanner(failure.error.toString()),
            ],
          ],
        );
      },
    );
  }
}
