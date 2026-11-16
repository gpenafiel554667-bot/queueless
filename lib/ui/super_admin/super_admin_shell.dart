import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/place_repository.dart';
import '../../data/repositories/super_admin_repository.dart';
import '../admin/admin_tab_state.dart';
import 'add_business_screen.dart';
import 'businesses_screen.dart';
import 'super_admin_view_model.dart';
import 'terms_screen.dart';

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
    return Scaffold(
      body: IndexedStack(
        index: tabs.index,
        children: const [
          BusinessesScreen(),
          AddBusinessScreen(),
          TermsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: tabs.index,
        onDestinationSelected: tabs.go,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront),
              label: 'Businesses'),
          NavigationDestination(
              icon: Icon(Icons.add_business_outlined),
              selectedIcon: Icon(Icons.add_business),
              label: 'Add business'),
          NavigationDestination(
              icon: Icon(Icons.description_outlined),
              selectedIcon: Icon(Icons.description),
              label: 'Terms'),
        ],
      ),
    );
  }
}