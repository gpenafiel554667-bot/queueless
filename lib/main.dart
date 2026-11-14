import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/place_repository.dart';
import 'data/repositories/queue_repository.dart';
import 'data/services/auth_service.dart';
import 'data/services/place_service.dart';
import 'data/services/queue_service.dart';
import 'firebase_options.dart';
import 'ui/auth/auth_gate.dart';
import 'ui/auth/auth_view_model.dart';
import 'ui/user/user_tab_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final authRepo = AuthRepository(AuthService());
  final placeRepo = PlaceRepository(PlaceService());
  final queueRepo = QueueRepository(QueueService());
  runApp(MultiProvider(
    providers: [
      Provider<PlaceRepository>.value(value: placeRepo),
      Provider<QueueRepository>.value(value: queueRepo),
      ChangeNotifierProvider(create: (_) => AuthViewModel(authRepo)),
            ChangeNotifierProvider(create: (_) => UserTabState()),
    ],
    child: const QueueLessApp(),
  ));
}

class QueueLessApp extends StatelessWidget {
  const QueueLessApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'QueueLess',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const AuthGate(),
      );
}