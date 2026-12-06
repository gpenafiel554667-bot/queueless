import 'package:flutter/material.dart';

import '../../core/app_info.dart';
import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';

class PrivacyNoticeScreen extends StatelessWidget {
  const PrivacyNoticeScreen({super.key, this.showAcceptButton = false});

  final bool showAcceptButton;

  static const _sections = <(String, String)>[
    (
      'What we collect',
      'Your name and email, your queue records (ticket number, place, and times), and your alert setting. If you send a report, we also keep the message and your email so we can reply.',
    ),
    (
      'Why we collect it',
      'Only to run your queue: to give you a number, show your place in line, alert you, and show your history. We do not sell your data or use it for advertising.',
    ),
    (
      'Who can see it',
      'You see your own data. The staff of a business see only the ticket numbers and status in their own line, not your name or email. The QueueLess developer can see reports and feedback you send.',
    ),
    (
      'Where it is kept',
      'In Google Firebase (login and database). Photos of businesses are kept in Cloudinary. We do not store customer photos.',
    ),
    (
      'How long',
      'Your profile and records are kept while your account exists. If you delete your account, your profile and login are removed. Past queue records stay with an anonymous ID and a ticket number, and no longer point to you.',
    ),
    (
      'Your rights',
      'Under the Data Privacy Act of 2012 (RA 10173) you may ask to see, correct, or delete your data, and you may object to how it is used. You can delete your account in Profile at any time.',
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Privacy notice')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          const Text('How QueueLess handles your data', style: AppText.heading),
          const SizedBox(height: 4),
          const Text('A short notice for this pilot', style: AppText.caption),
          if (showAcceptButton) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.queueLessColors.surfaceRaised,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: context.queueLessColors.border),
              ),
              child: Text(
                AppStrings.of(context).text(
                  'Guest access uses a temporary ID. Your active ticket stays on this device until you create an account. Clearing app data can remove access to it.',
                ),
                style: const TextStyle(height: 1.4),
              ),
            ),
          ],
          const SizedBox(height: 20),
          for (final s in _sections) ...[
            Text(
              s.$1,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(s.$2, style: const TextStyle(height: 1.45)),
            const SizedBox(height: 18),
          ],
          Text(
            'Questions? Contact the developer: ${AppInfo.developerContact}',
            style: AppText.caption,
          ),
        ],
      ),
    ),
    bottomNavigationBar: showAcceptButton
        ? SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  AppStrings.of(context).text('Agree and continue as guest'),
                ),
              ),
            ),
          )
        : null,
  );
}
