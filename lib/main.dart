import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/history_provider.dart';
import 'providers/menu_provider.dart';
import 'providers/orders_provider.dart';
import 'screens/auth_gate.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

/// Runs when a push arrives while the app is closed. The system shows the
/// notification itself; Firebase just needs to be initialised.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.surface,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  var firebaseReady = false;
  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      firebaseReady = true;
    } catch (_) {
      firebaseReady = false;
    }
  }

  final notifications = NotificationService();

  runApp(
    MultiProvider(
      providers: [
        Provider<NotificationService>.value(value: notifications),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(firebaseReady: firebaseReady, notifications: notifications),
        ),
        // These live above the Navigator so every pushed screen can use them.
        // They only touch Firestore while an admin is signed in.
        ChangeNotifierProxyProvider<AuthProvider, OrdersProvider>(
          lazy: false,
          create: (_) => OrdersProvider(notifications),
          update: (_, auth, orders) {
            orders!.setActive(auth.isAuthorized);
            return orders;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, MenuProvider>(
          lazy: false,
          create: (_) => MenuProvider(),
          update: (_, auth, menu) {
            menu!.setActive(auth.isAuthorized);
            return menu;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, HistoryProvider>(
          lazy: false,
          create: (_) => HistoryProvider(),
          update: (_, auth, history) {
            history!.setActive(auth.isAuthorized);
            return history;
          },
        ),
      ],
      child: AdminApp(firebaseReady: firebaseReady),
    ),
  );
}

class AdminApp extends StatelessWidget {
  final bool firebaseReady;
  const AdminApp({super.key, required this.firebaseReady});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'USMAN KA HOTEL - ADMIN',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: AuthGate(firebaseReady: firebaseReady),
    );
  }
}
