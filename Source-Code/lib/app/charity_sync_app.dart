import 'package:charitysync/app/app_shell.dart';
import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/features/auth/data/firebase_auth_repository.dart';
import 'package:charitysync/features/auth/domain/auth_repository.dart';
import 'package:charitysync/features/onboarding/presentation/splash_screen.dart';
import 'package:flutter/material.dart';

class CharitySyncApp extends StatelessWidget {
  const CharitySyncApp({super.key, this.authRepository});

  final AuthRepository? authRepository;

  @override
  Widget build(BuildContext context) {
    final repository = authRepository ?? FirebaseAuthRepository();

    return MaterialApp(
      title: 'CharitySync',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routes: {
        '/welcome': (_) => SplashScreen(authRepository: repository),
      },
      home: repository.hasCurrentUser
          ? AppShell(authRepository: repository)
          : SplashScreen(authRepository: repository),
    );
  }
}
