import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/place_repository.dart';
import 'admin_dashboard_screen.dart';
import 'admin_tab_state.dart';
import 'admin_view_model.dart';
import 'manage_queue_screen.dart';
import 'place_settings_screen.dart';
import '../profile/profile_screen.dart';
import '../auth/auth_view_model.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (c) => AdminViewModel(
          admin: c.read<AdminRepository>(),
          places: c.read<PlaceRepository>(),
          allowedPlaceIds: c.read<AuthViewModel>().user?.placeIds ?? const [],
        ),
      ),
      ChangeNotifierProvider(create: (_) => AdminTabState()),
    ],
    child: const _Shell(),
  );
}

class _Shell extends StatelessWidget {
  const _Shell();

  @override
  Widget build(BuildContext context) {
    final tabs = context.watch<AdminTabState>();
    final strings = AppStrings.of(context);
    return Scaffold(
      body: IndexedStack(
        index: tabs.index,
        children: const [
          AdminDashboardScreen(),
          ManageQueueScreen(),
          PlaceSettingsScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
              backgroundColor: context.queueLessColors.surface,
              selectedIndex: tabs.index,
              onDestinationSelected: tabs.go,
              destinations: [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: strings.text('Dashboard'),
                ),
                NavigationDestination(
                  icon: Icon(Icons.format_list_numbered),
                  selectedIcon: Icon(Icons.format_list_numbered),
                  label: strings.text('Queue'),
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: strings.text('Place'),
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: strings.text('Settings'),
                ),
              ],
            ),
    );
  }
}
