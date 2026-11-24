import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/app_user.dart';
import '../auth/auth_view_model.dart';
import '../history/history_screen.dart';
import '../support/feedback_screen.dart';
import '../support/my_reports_screen.dart';
import '../support/report_screen.dart';
import 'delete_account_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _open(BuildContext context, Widget screen) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final user = auth.user;
    final name = (user?.displayName ?? '').trim();
    final initials = name.isEmpty
        ? '?'
        : name
            .split(RegExp(r'\s+'))
            .take(2)
            .map((p) => p[0].toUpperCase())
            .join();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Profile',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE3E7EF)),
                    ),
                    child: Row(children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: const Color(0xFFE0E8FF),
                        child: Text(initials,
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1B3FCC))),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name.isEmpty ? 'Customer' : name,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w700)),
                            Text(user?.email ?? '',
                                style:
                                    const TextStyle(color: AppColors.muted)),
                          ],
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  const HintLine(
                      'We keep only your name, email, and queue records.'),
                  const SizedBox(height: 16),
                  _MenuRow(
                    icon: Icons.history,
                    title: 'Queue history',
                    subtitle: 'Your past visits',
                    onTap: () => _open(context, const HistoryScreen()),
                  ),
                  _MenuRow(
                    icon: Icons.report_problem_outlined,
                    title: 'Report a problem',
                    subtitle: 'Tell us what went wrong',
                    onTap: () => _open(context, const ReportScreen()),
                  ),
                  _MenuRow(
                    icon: Icons.fact_check_outlined,
                    title: 'My reports',
                    subtitle: 'See if they are fixed',
                    onTap: () => _open(context, const MyReportsScreen()),
                  ),
                  _MenuRow(
                    icon: Icons.rate_review_outlined,
                    title: 'Send feedback',
                    subtitle: 'Rate QueueLess',
                    onTap: () => _open(context, const FeedbackScreen()),
                  ),
                  if (user?.role == UserRole.user)
                    _MenuRow(
                      icon: Icons.delete_outline,
                      title: 'Delete account',
                      subtitle: 'Remove your profile and login',
                      danger: true,
                      onTap: () => _open(context, const DeleteAccountScreen()),
                    ),
                ]),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56)),
                onPressed: auth.signOut,
                child: const Text('Log out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.skippedFg : AppColors.ink;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFE3E7EF)),
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Icon(icon, color: color),
          title: Text(title,
              style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}