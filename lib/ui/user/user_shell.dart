import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_alert.dart';
import '../../data/repositories/account_repository.dart';
import '../../data/repositories/place_repository.dart';
import '../../data/repositories/queue_repository.dart';
import '../../data/repositories/push_notification_repository.dart';
import '../alerts/alerts_screen.dart';
import '../alerts/alerts_view_model.dart';
import '../auth/auth_view_model.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import '../queue/my_queue_screen.dart';
import '../queue/my_queue_view_model.dart';
import 'user_tab_state.dart';

class UserShell extends StatelessWidget {
  const UserShell({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthViewModel>().user;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          lazy: false,
          create: (c) => MyQueueViewModel(
            queues: c.read<QueueRepository>(),
            places: c.read<PlaceRepository>(),
          ),
        ),
        ChangeNotifierProvider(
          lazy: false,
          create: (c) => AlertsViewModel(
            queue: c.read<MyQueueViewModel>(),
            account: c.read<AccountRepository>(),
            pushNotifications: c.read<PushNotificationRepository>(),
            uid: user?.uid ?? '',
            initialAhead: user?.alertAhead ?? 2,
          ),
        ),
      ],
      child: const _Shell(),
    );
  }
}

class _Shell extends StatefulWidget {
  const _Shell();

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  StreamSubscription<AppAlert>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = context.read<AlertsViewModel>().fresh.listen(_show);
  }

  void _show(AppAlert a) {
    HapticFeedback.heavyImpact();
    if (!mounted) return;
    final strings = AppStrings.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 6),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.text(a.title),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(strings.text(a.message)),
          ],
        ),
        action: SnackBarAction(
          label: strings.text('View'),
          onPressed: () => context.read<UserTabState>().go(1),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = context.watch<UserTabState>();
    final strings = AppStrings.of(context);
    return Scaffold(
      body: IndexedStack(
        index: tabs.index,
        children: const [
          HomeScreen(),
          MyQueueScreen(),
          AlertsScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: context.queueLessColors.surface,
        selectedIndex: tabs.index,
        onDestinationSelected: tabs.go,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: strings.text('Home'),
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number),
            label: strings.text('My Queue'),
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications),
            label: strings.text('Alerts'),
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: strings.text('Profile'),
          ),
        ],
      ),
    );
  }
}
