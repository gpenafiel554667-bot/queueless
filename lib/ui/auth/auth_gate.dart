import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../admin/admin_dashboard_screen.dart';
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
    if (vm.user == null) return const LoginScreen();
       return vm.isAdmin ? const AdminDashboardScreen() : const UserShell();
  }
}