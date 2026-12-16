import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/admin_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/place_repository.dart';
import 'data/repositories/queue_repository.dart';
import 'data/services/admin_service.dart';
import 'data/services/auth_service.dart';
import 'data/services/place_service.dart';
import 'data/services/queue_service.dart';
import 'firebase_options.dart';
import 'ui/auth/auth_gate.dart';
import 'ui/auth/auth_view_model.dart';
import 'ui/user/user_tab_state.dart';
import 'data/repositories/super_admin_repository.dart';
import 'data/services/super_admin_service.dart';
import 'core/widgets/offline_gate.dart';
import 'data/repositories/account_repository.dart';
import 'ui/profile/profile_view_model.dart';
import 'data/repositories/connectivity_repository.dart';
import 'data/services/account_service.dart';
import 'data/services/connectivity_service.dart';
import 'ui/shared/connectivity_view_model.dart';
import 'data/repositories/history_repository.dart';
import 'data/repositories/report_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/history_service.dart';
import 'data/services/report_service.dart';
import 'data/services/settings_service.dart';
import 'ui/onboarding/onboarding_view_model.dart';
import 'ui/shared/language_view_model.dart';
import 'ui/shared/appearance_view_model.dart';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;

import 'data/repositories/photo_repository.dart';
import 'data/services/photo_service.dart';
import 'data/repositories/business_application_repository.dart';
import 'data/services/business_application_service.dart';
import 'ui/auth/business_application_view_model.dart';
import 'data/repositories/push_notification_repository.dart';
import 'data/services/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(
      queueLessBackgroundMessageHandler,
    );
  }

  if (!kIsWeb) {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kReleaseMode
          ? const AndroidPlayIntegrityProvider()
          : const AndroidDebugProvider(),
    );
  }

  final authRepo = AuthRepository(AuthService());
  final placeRepo = PlaceRepository(PlaceService());
  final queueRepo = QueueRepository(QueueService());
  final adminRepo = AdminRepository(AdminService());
  final superAdminRepo = SuperAdminRepository(SuperAdminService());
  final accountRepo = AccountRepository(AccountService());
  final connectivityRepo = ConnectivityRepository(ConnectivityService());
  final historyRepo = HistoryRepository(HistoryService());
  final reportRepo = ReportRepository(ReportService());
  final settingsRepo = SettingsRepository(SettingsService());
  final photoRepo = PhotoRepository(PhotoService());
  final businessApplicationRepo = BusinessApplicationRepository(
    BusinessApplicationService(),
  );
  final pushNotificationRepo = PushNotificationRepository(
    PushNotificationService(),
  );
  runApp(
    MultiProvider(
      providers: [
        Provider<PlaceRepository>.value(value: placeRepo),
        Provider<QueueRepository>.value(value: queueRepo),
        Provider<AdminRepository>.value(value: adminRepo),
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(authRepo, push: pushNotificationRepo),
        ),
        ChangeNotifierProvider(create: (_) => UserTabState()),
        Provider<SuperAdminRepository>.value(value: superAdminRepo),
        Provider<AccountRepository>.value(value: accountRepo),
        ChangeNotifierProvider(
          create: (_) => ProfileViewModel(accountRepo, photoRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => ConnectivityViewModel(connectivityRepo),
        ),
        Provider<HistoryRepository>.value(value: historyRepo),
        Provider<ReportRepository>.value(value: reportRepo),
        ChangeNotifierProvider(
          create: (_) => OnboardingViewModel(settingsRepo),
        ),
        ChangeNotifierProvider(create: (_) => LanguageViewModel(settingsRepo)),
        ChangeNotifierProvider(
          create: (_) => AppearanceViewModel(settingsRepo),
        ),
        Provider<PhotoRepository>.value(value: photoRepo),
        Provider<BusinessApplicationRepository>.value(
          value: businessApplicationRepo,
        ),
        Provider<PushNotificationRepository>.value(value: pushNotificationRepo),
        ChangeNotifierProvider(
          create: (_) => BusinessApplicationViewModel(businessApplicationRepo),
        ),
      ],
      child: const QueueLessApp(),
    ),
  );
}

class QueueLessApp extends StatelessWidget {
  const QueueLessApp({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageViewModel>().strings;
    final appearance = context.watch<AppearanceViewModel>();
    return MaterialApp(
      title: 'QueueLess',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      darkTheme: buildTheme(brightness: Brightness.dark),
      themeMode: appearance.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: const AuthGate(),
      builder: (context, child) => AppStringsScope(
        strings: strings,
        child: OfflineGate(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
