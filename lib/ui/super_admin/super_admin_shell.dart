import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/place_repository.dart';
import '../../data/repositories/report_repository.dart';
import '../../data/repositories/super_admin_repository.dart';
import '../admin/admin_tab_state.dart';
import 'add_business_screen.dart';
import 'businesses_screen.dart';
import 'reports_admin_screen.dart';
import 'reports_admin_view_model.dart';
import 'super_admin_view_model.dart';
import 'terms_screen.dart';
import '../profile/profile_screen.dart';

class SuperAdminShell extends StatelessWidget {
  const SuperAdminShell({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (c) => SuperAdminViewModel(
          repo: c.read<SuperAdminRepository>(),
          places: c.read<PlaceRepository>(),
        ),
      ),
      ChangeNotifierProvider(
        create: (c) => ReportsAdminViewModel(c.read<ReportRepository>()),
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
          BusinessesScreen(),
          AddBusinessScreen(),
          ReportsAdminScreen(),
          TermsScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
              backgroundColor: context.queueLessColors.surface,
              selectedIndex: tabs.index,
              onDestinationSelected: tabs.go,
              destinations: [
                NavigationDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront),
                  label: strings.text('Businesses'),
                ),
                NavigationDestination(
                  icon: Icon(Icons.add_business_outlined),
                  selectedIcon: Icon(Icons.add_business),
                  label: strings.text('Add'),
                ),
                NavigationDestination(
                  icon: Icon(Icons.report_problem_outlined),
                  selectedIcon: Icon(Icons.report_problem),
                  label: strings.text('Reports'),
                ),
                NavigationDestination(
                  icon: Icon(Icons.description_outlined),
                  selectedIcon: Icon(Icons.description),
                  label: strings.text('Terms'),
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: strings.text('Settings'),
                ),
              ],
            ),
    );
  }
}
