import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../admin/admin_shell.dart';
import '../onboarding/onboarding_view_model.dart';
import '../onboarding/splash_screen.dart';
import '../onboarding/welcome_screen.dart';
import '../super_admin/super_admin_shell.dart';
import '../user/user_shell.dart';
import 'auth_view_model.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    final onboarding = context.watch<OnboardingViewModel>();
    if (!vm.ready || !onboarding.loaded) return const SplashScreen();

    final user = vm.user;
    if (user == null) {
      return onboarding.seen ? const LoginScreen() : const WelcomeScreen();
    }
    if (vm.isSuperAdmin) return const SuperAdminShell();
    if (vm.isAdmin) {
      // The key restarts the admin screens if the assigned places change.
      return AdminShell(key: ValueKey(user.placeIds.join(',')));
    }
    return const UserShell();
  }
}