import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const _seedColor = Color(0xFF087F68);

  static final light = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seedColor,
      primary: _seedColor,
      surface: const Color(0xFFF8FAF8),
    ),
    scaffoldBackgroundColor: const Color(0xFFF8FAF8),
    useMaterial3: true,
  );
}
