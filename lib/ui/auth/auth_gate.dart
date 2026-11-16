import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../admin/admin_shell.dart';
import '../super_admin/super_admin_shell.dart';
import '../user/user_shell.dart';
import 'auth_view_model.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    if (!vm.ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = vm.user;
    if (user == null) return const LoginScreen();
    if (vm.isSuperAdmin) return const SuperAdminShell();
    if (vm.isAdmin) {
      // The key restarts the admin screens if the assigned places change.
      return AdminShell(key: ValueKey(user.placeIds.join(',')));
    }
    return const UserShell();
  }
}