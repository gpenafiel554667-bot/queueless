import 'package:flutter/material.dart';
import '../../core/app_info.dart';
import '../../core/terms_text.dart';
import '../../core/theme/app_theme.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key, this.showBack = false});
  final bool showBack;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: showBack
            ? AppBar(
                backgroundColor: AppColors.bg,
                surfaceTintColor: Colors.transparent)
            : null,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text('Terms and Conditions',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('Version ${AppInfo.termsVersion} - for business partners',
                  style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 16),
              for (final s in termsSections) ...[
                Text(s.title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(s.body, style: const TextStyle(height: 1.4)),
                const SizedBox(height: 16),
              ],
              Text('Questions? Contact the developer: ${AppInfo.developerContact}',
                  style: const TextStyle(color: AppColors.muted)),
            ],
          ),
        ),
      );
}