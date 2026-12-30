import 'package:charitysync/app/app_shell.dart';
import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/features/auth/data/firebase_auth_repository.dart';
import 'package:charitysync/features/auth/domain/auth_repository.dart';
import 'package:charitysync/features/donations/data/firebase_donation_repository.dart';
import 'package:charitysync/features/donations/domain/donation_repository.dart';
import 'package:charitysync/features/expenses/data/firebase_expense_repository.dart';
import 'package:charitysync/features/expenses/domain/expense_repository.dart';
import 'package:charitysync/features/onboarding/presentation/splash_screen.dart';
import 'package:charitysync/features/projects/data/firebase_project_repository.dart';
import 'package:charitysync/features/projects/domain/project_repository.dart';
import 'package:flutter/material.dart';

class CharitySyncApp extends StatelessWidget {
  const CharitySyncApp({
    super.key,
    this.authRepository,
    this.projectRepository,
    this.donationRepository,
    this.expenseRepository,
  });

  final AuthRepository? authRepository;
  final ProjectRepository? projectRepository;
  final DonationRepository? donationRepository;
  final ExpenseRepository? expenseRepository;

  @override
  Widget build(BuildContext context) {
    final repository = authRepository ?? FirebaseAuthRepository();
    final projects = projectRepository ?? FirebaseProjectRepository();
    final donations = donationRepository ?? FirebaseDonationRepository();
    final expenses = expenseRepository ?? FirebaseExpenseRepository();

    return MaterialApp(
      title: 'CharitySync',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routes: {
        '/welcome': (_) => SplashScreen(
              authRepository: repository,
              projectRepository: projects,
              donationRepository: donations,
              expenseRepository: expenses,
            ),
      },
      home: repository.hasCurrentUser
          ? AppShell(
              authRepository: repository,
              projectRepository: projects,
              donationRepository: donations,
              expenseRepository: expenses,
            )
          : SplashScreen(
              authRepository: repository,
              projectRepository: projects,
              donationRepository: donations,
              expenseRepository: expenses,
            ),
    );
  }
}
