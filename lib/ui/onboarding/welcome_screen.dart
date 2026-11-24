import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_logo.dart';
import '../auth/sign_up_screen.dart';
import 'onboarding_view_model.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.read<OnboardingViewModel>();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(children: const [
                  SizedBox(height: 16),
                  Align(
                      alignment: Alignment.centerLeft,
                      child: AppLogo(size: 72)),
                  SizedBox(height: 24),
                  Text('Skip the line, not the service.',
                      style: TextStyle(
                          fontSize: 30, fontWeight: FontWeight.w700, height: 1.15)),
                  SizedBox(height: 8),
                  Text(
                      'Join queues from your phone and come back when it is almost your turn.',
                      style: TextStyle(color: AppColors.muted, fontSize: 16)),
                  SizedBox(height: 24),
                  _Step('1', 'Pick a place',
                      'Clinics, barbershops, and offices near you.'),
                  _Step('2', 'Get your number',
                      'Join the line from your phone.'),
                  _Step('3', 'Come when called',
                      'We alert you when your turn is near.'),
                ]),
              ),
              FilledButton(
                onPressed: () async {
                  final nav = Navigator.of(context);
                  await vm.finish();
                  nav.push(MaterialPageRoute(
                      builder: (_) => const SignUpScreen()));
                },
                child: const Text('Create account'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: vm.finish,
                child: const Text('I already have an account'),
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE3E7EF)),
        ),
        child: Row(children: [
          SizedBox(
            width: 32,
            child: Text(number,
                style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: AppColors.blue)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(subtitle,
                    style: const TextStyle(color: AppColors.muted)),
              ],
            ),
          ),
        ]),
      );
}