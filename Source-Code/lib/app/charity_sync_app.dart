import 'package:charitysync/app/app_shell.dart';
import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/features/auth/data/firebase_auth_repository.dart';
import 'package:charitysync/features/auth/domain/auth_repository.dart';
import 'package:charitysync/features/onboarding/presentation/splash_screen.dart';
import 'package:charitysync/features/projects/data/firebase_project_repository.dart';
import 'package:charitysync/features/projects/domain/project_repository.dart';
import 'package:flutter/material.dart';

class CharitySyncApp extends StatelessWidget {
  const CharitySyncApp({
    super.key,
    this.authRepository,
    this.projectRepository,
  });

  final AuthRepository? authRepository;
  final ProjectRepository? projectRepository;

  @override
  Widget build(BuildContext context) {
    final repository = authRepository ?? FirebaseAuthRepository();
    final projects = projectRepository ?? FirebaseProjectRepository();

    return MaterialApp(
      title: 'CharitySync',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routes: {
        '/welcome': (_) => SplashScreen(
              authRepository: repository,
              projectRepository: projects,
            ),
      },
      home: repository.hasCurrentUser
          ? AppShell(
              authRepository: repository,
              projectRepository: projects,
            )
          : SplashScreen(
              authRepository: repository,
              projectRepository: projects,
            ),
    );
  }
}
