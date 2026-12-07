import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'home_shell.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  final bool firebaseReady;
  const AuthGate({super.key, required this.firebaseReady});

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthProvider, AuthStatus>((a) => a.status);

    final Widget child;
    switch (status) {
      case AuthStatus.initializing:
        child = const Scaffold(
          key: ValueKey('splash'),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.restaurant, size: 56, color: AppColors.gold),
                SizedBox(height: 20),
                CircularProgressIndicator(),
              ],
            ),
          ),
        );
        break;
      case AuthStatus.signedOut:
        child = LoginScreen(key: const ValueKey('login'), firebaseReady: firebaseReady);
        break;
      case AuthStatus.authorized:
        child = const HomeShell(key: ValueKey('home'));
        break;
    }

    return AnimatedSwitcher(duration: const Duration(milliseconds: 350), child: child);
  }
}
