import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/ticket_card.dart';
import '../admin/admin_tab_state.dart';
import '../auth/auth_view_model.dart';
import 'super_admin_view_model.dart';

class BusinessesScreen extends StatelessWidget {
  const BusinessesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuperAdminViewModel>();
    final auth = context.watch<AuthViewModel>();

    Widget body;
    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(title: 'Something went wrong', message: vm.error!);
    } else if (vm.places.isEmpty) {
      body = Column(children: [
        const Expanded(
          child: EmptyState(
              title: 'No businesses yet',
              message: 'Add the first business and its owner account.'),
        ),
        FilledButton(
          onPressed: () => context.read<AdminTabState>().go(1),
          child: const Text('Add business'),
        ),
      ]);
    } else {
      body = ListView.separated(
        itemCount: vm.places.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final p = vm.places[i];
          final owners = vm.ownersOf(p.id);
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE3E7EF)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(p.name,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700)),
                  ),
                  StatusTag(
                    p.isOpen ? 'Open' : 'Closed',
                    p.isOpen ? const Color(0xFFE0E8FF) : AppColors.doneBg,
                    p.isOpen ? const Color(0xFF1B3FCC) : AppColors.doneFg,
                  ),
                ]),
                const SizedBox(height: 4),
                Text('${p.address} - ${p.type}',
                    style: const TextStyle(color: AppColors.muted)),
                const SizedBox(height: 8),
                Text(
                  owners.isEmpty
                      ? 'No owner account yet'
                      : 'Owner: ${owners.map((o) => '${o.displayName} (${o.email})').join(', ')}',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          );
        },
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                const Expanded(
                  child: Text('Businesses',
                      style: TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w700)),
                ),
                IconButton(
                  tooltip: 'Log out',
                  onPressed: auth.signOut,
                  icon: const Icon(Icons.logout),
                ),
              ]),
              const SizedBox(height: 16),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}