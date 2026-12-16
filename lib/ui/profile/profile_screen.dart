import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_user.dart';
import '../../domain/photo_rules.dart';
import '../auth/auth_view_model.dart';
import '../auth/business_application_screen.dart';
import '../auth/sign_up_screen.dart';
import 'edit_profile_screen.dart';
import '../history/history_screen.dart';
import '../shared/appearance_view_model.dart';
import '../shared/language_menu_button.dart';
import '../shared/language_view_model.dart';
import '../support/feedback_screen.dart';
import '../support/my_reports_screen.dart';
import '../support/report_screen.dart';
import 'delete_account_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  Future<void> _editProfile() async {
    final updated = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const EditProfileScreen()));
    if (mounted && updated == true) {
      _showMessage(AppStrings.of(context).text('Profile updated.'));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _switchGuestToExistingAccount(AppUser user) async {
    final strings = AppStrings.of(context);
    if (user.activeTicketId != null) {
      _showMessage(
        strings.text('Finish your guest queue before switching accounts.'),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.text('Switch accounts?')),
        content: Text(
          strings.text(
            'Your guest queue history will stay on this guest profile and will not transfer.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.text('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.text('Log in')),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) {
      await context.read<AuthViewModel>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final language = context.watch<LanguageViewModel>();
    final appearance = context.watch<AppearanceViewModel>();
    final strings = AppStrings.of(context);
    final user = auth.user;
    final name = (user?.displayName ?? '').trim();
    final initials = name.isEmpty
        ? '?'
        : name
              .split(RegExp(r'\s+'))
              .take(2)
              .map((part) => part[0].toUpperCase())
              .join();
    final photoUrl = user?.profilePhotoUrl;
    final validPhoto = photoUrl != null && PhotoRules.isValidUrl(photoUrl);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.text('Profile & Settings'),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: context.queueLessColors.surfaceRaised,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: context.queueLessColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Semantics(
                                label: strings.text('Profile photo'),
                                child: CircleAvatar(
                                  radius: 36,
                                  backgroundColor:
                                      context.queueLessColors.primarySoft,
                                  child: validPhoto
                                      ? ClipOval(
                                          child: Image.network(
                                            PhotoRules.optimize(
                                              photoUrl,
                                              width: 180,
                                            ),
                                            width: 72,
                                            height: 72,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                _initials(initials),
                                          ),
                                        )
                                      : _initials(initials),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name.isEmpty
                                          ? strings.text('Customer')
                                          : name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      user?.isAnonymous == true
                                          ? strings.text('Guest access')
                                          : user?.email ?? '',
                                      style: TextStyle(
                                        color: context.queueLessColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: user == null ? null : _editProfile,
                            icon: const Icon(Icons.edit_outlined),
                            label: Text(strings.text('Edit profile')),
                          ),
                        ],
                      ),
                    ),
                    if (user?.isAnonymous == true) ...[
                      const SizedBox(height: 12),
                      _MenuRow(
                        icon: Icons.person_add_alt_1_outlined,
                        title: strings.text('Create an account'),
                        subtitle: strings.text(
                          'Link an email and password to keep access to this profile.',
                        ),
                        onTap: () => _open(context, const SignUpScreen()),
                      ),
                      _MenuRow(
                        icon: Icons.login,
                        title: strings.text('Log in to an existing account'),
                        subtitle: strings.text(
                          'Guest queue history will not transfer.',
                        ),
                        onTap: () => _switchGuestToExistingAccount(user!),
                      ),
                    ],
                    if (user?.role == UserRole.user &&
                        user?.isAnonymous != true &&
                        user?.businessApplicationStatus == 'pending') ...[
                      const SizedBox(height: 12),
                      Card(
                        color: context.queueLessColors.surfaceRaised,
                        child: ListTile(
                          leading: const Icon(Icons.hourglass_top),
                          title: Text(
                            strings.text('Business application pending'),
                          ),
                          subtitle: Text(
                            strings.text(
                              'The super admin is reviewing your business details.',
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (user?.role == UserRole.user &&
                        user?.isAnonymous != true &&
                        user?.businessApplicationStatus != 'pending' &&
                        user?.businessApplicationStatus != 'approved') ...[
                      const SizedBox(height: 12),
                      _MenuRow(
                        icon: user?.businessApplicationStatus == 'rejected'
                            ? Icons.edit_note
                            : Icons.storefront_outlined,
                        title: strings.text(
                          user?.businessApplicationStatus == 'rejected'
                              ? 'Update business application'
                              : 'Apply to manage a business',
                        ),
                        subtitle: strings.text(
                          user?.businessApplicationStatus == 'rejected'
                              ? 'Review the details and submit again.'
                              : 'Submit your business details for super admin review.',
                        ),
                        onTap: () =>
                            _open(context, const BusinessApplicationScreen()),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Card(
                      color: context.queueLessColors.surfaceRaised,
                      child: ListTile(
                        leading: const Icon(Icons.language),
                        title: Text(strings.text('Language')),
                        subtitle: Text(language.language.label),
                        trailing: const LanguageMenuButton(),
                      ),
                    ),
                    Card(
                      color: context.queueLessColors.surfaceRaised,
                      child: SwitchListTile(
                        secondary: const Icon(Icons.dark_mode_outlined),
                        title: Text(strings.text('Dark mode')),
                        value: appearance.darkMode,
                        onChanged: appearance.loaded && !appearance.saving
                            ? appearance.setDarkMode
                            : null,
                      ),
                    ),
                    if (user?.role == UserRole.user) ...[
                      const SizedBox(height: 12),
                      _MenuRow(
                        icon: Icons.history,
                        title: strings.text('Queue history'),
                        subtitle: strings.text('Your past visits'),
                        onTap: () => _open(context, const HistoryScreen()),
                      ),
                    ],
                    _MenuRow(
                      icon: Icons.report_problem_outlined,
                      title: strings.text('Report a problem'),
                      subtitle: strings.text('Tell us what went wrong'),
                      onTap: () => _open(context, const ReportScreen()),
                    ),
                    _MenuRow(
                      icon: Icons.fact_check_outlined,
                      title: strings.text('My reports'),
                      subtitle: strings.text('See if they are fixed'),
                      onTap: () => _open(context, const MyReportsScreen()),
                    ),
                    _MenuRow(
                      icon: Icons.rate_review_outlined,
                      title: strings.text('Send feedback'),
                      subtitle: strings.text('Rate QueueLess'),
                      onTap: () => _open(context, const FeedbackScreen()),
                    ),
                    if (user?.role == UserRole.user &&
                        user?.isAnonymous != true)
                      _MenuRow(
                        icon: Icons.delete_outline,
                        title: strings.text('Delete account'),
                        subtitle: strings.text('Remove your profile and login'),
                        danger: true,
                        onTap: () =>
                            _open(context, const DeleteAccountScreen()),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (user?.isAnonymous != true)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: auth.signOut,
                  child: Text(strings.text('Log out')),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _initials(String initials) => Text(
    initials,
    style: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: context.queueLessColors.primaryDark,
    ),
  );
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
    final color = danger
        ? context.queueLessColors.danger
        : context.queueLessColors.ink;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: context.queueLessColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: context.queueLessColors.border),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          leading: Icon(icon, color: color),
          title: Text(
            title,
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}
