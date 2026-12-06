import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/motion.dart';
import '../auth/sign_up_screen.dart';
import '../auth/guest_access_button.dart';
import '../shared/language_menu_button.dart';
import 'onboarding_view_model.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.read<OnboardingViewModel>();
    return Scaffold(
      appBar: AppBar(actions: const [LanguageMenuButton()]),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    SizedBox(height: 16),
                    FadeSlideIn(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AppLogo(size: 72),
                      ),
                    ),
                    SizedBox(height: 24),
                    FadeSlideIn(
                      delay: Duration(milliseconds: 80),
                      child: Text(
                        AppStrings.of(context)
                            .text('Skip the line, not the service.'),
                        style: AppText.title,
                      ),
                    ),
                    SizedBox(height: 8),
                    FadeSlideIn(
                      delay: Duration(milliseconds: 140),
                      child: Text(
                        AppStrings.of(context).text(
                          'Join queues from your phone and come back when it is almost your turn.',
                        ),
                        style: AppText.subtitle,
                      ),
                    ),
                    SizedBox(height: 24),
                    FadeSlideIn(
                      delay: Duration(milliseconds: 220),
                      child: _Step(
                        '1',
                        AppStrings.of(context).text('Pick a place'),
                        AppStrings.of(
                          context,
                        ).text('Clinics, barbershops, and offices near you.'),
                      ),
                    ),
                    FadeSlideIn(
                      delay: Duration(milliseconds: 300),
                      child: _Step(
                        '2',
                        AppStrings.of(context).text('Get your number'),
                        AppStrings.of(context)
                            .text('Join the line from your phone.'),
                      ),
                    ),
                    FadeSlideIn(
                      delay: Duration(milliseconds: 380),
                      child: _Step(
                        '3',
                        AppStrings.of(context).text('Come when called'),
                        AppStrings.of(context)
                            .text('We alert you when your turn is near.'),
                      ),
                    ),
                  ],
                ),
              ),
              GuestAccessButton(primary: true, beforeStart: vm.finish),
              const SizedBox(height: 8),
              SecondaryButton(
                label: AppStrings.of(context).text('Create account'),
                onPressed: () async {
                  final nav = Navigator.of(context);
                  await vm.finish();
                  nav.push(
                    MaterialPageRoute(builder: (_) => const SignUpScreen()),
                  );
                },
              ),
              const SizedBox(height: 4),
              AppLink(
                AppStrings.of(context).text('I already have an account'),
                onPressed: vm.finish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.number, this.title, this.subtitle);
  final String number, title, subtitle;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.queueLessColors.surfaceRaised,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: context.queueLessColors.border),
    ),
    child: Row(
      children: [
        SizedBox(
          width: 32,
          child: Text(
            number,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: context.queueLessColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w700)),
              Text(
                subtitle,
                style: TextStyle(color: context.queueLessColors.muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
