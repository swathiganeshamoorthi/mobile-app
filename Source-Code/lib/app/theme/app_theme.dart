import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const primary = Color(0xFF2563EB);
  static const navy = Color(0xFF183B70);
  static const paleBlue = Color(0xFFEAF2FF);
  static const ink = Color(0xFF183153);
  static const mutedInk = Color(0xFF64748B);

  static final light = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      surface: const Color(0xFFF7F9FD),
    ),
    scaffoldBackgroundColor: const Color(0xFFF7F9FD),
    useMaterial3: true,
  );
}
