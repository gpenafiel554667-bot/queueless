import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/result.dart';
import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/motion.dart';
import '../shared/language_menu_button.dart';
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
    final strings = AppStrings.of(context);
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
                listenable: vm.send,
                builder: (context, _) {
                  final r = vm.send.result;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FadeSlideIn(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 36,
                              backgroundColor:
                                  context.queueLessColors.primarySoft,
                              child: Icon(
                                Icons.lock_reset,
                                size: 36,
                                color: context.queueLessColors.primary,
                              ),
                            ),
                            SizedBox(height: 20),
                            Text(
                              strings.text('Reset your password'),
                              textAlign: TextAlign.center,
                              style: AppText.title,
                            ),
                            SizedBox(height: 8),
                            Text(
                              strings.text(
                                'Enter your email and we will send you a reset link.',
                              ),
                              textAlign: TextAlign.center,
                              style: AppText.subtitle,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      AppTextField(
                        label: strings.text('Email'),
                        controller: _email,
                        keyboard: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.email],
                        onSubmitted: (_) => vm.send.execute(_email.text),
                      ),
                      AnimatedSize(
                        duration: motionDuration(
                          context,
                          const Duration(milliseconds: 200),
                        ),
                        alignment: Alignment.topCenter,
                        child: r is Failure<void>
                            ? Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: ErrorBanner(r.error.toString()),
                              )
                            : vm.send.completed
                            ? Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: SuccessBanner(
                                  strings.text(
                                    'If an account exists for that email, a reset link was sent. Check your spam folder too.',
                                  ),
                                ),
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: strings.text('Send reset link'),
                        loadingLabel: strings.text('Sending…'),
                        loading: vm.send.running,
                        onPressed: () => vm.send.execute(_email.text),
                      ),
                      const SizedBox(height: 8),
                      AppLink(
                        strings.text('Back to log in'),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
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
