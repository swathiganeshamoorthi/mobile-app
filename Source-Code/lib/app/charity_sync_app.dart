import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/features/onboarding/presentation/splash_screen.dart';
import 'package:flutter/material.dart';

class CharitySyncApp extends StatelessWidget {
  const CharitySyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CharitySync',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
    );
  }
}
