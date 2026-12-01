import 'package:flutter/material.dart';

class AppBrand {
  AppBrand._();

  static const String appName = 'Timmies Run';
  static const String tagline = 'Plan your daily Tim Hortons order';

  static const Color primaryRed = Color(0xFFC8102E);
  static const Color coffeeBrown = Color(0xFF4E2A1E);
  static const Color cream = Color(0xFFF7EFE3);
}

ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppBrand.primaryRed,
    primary: AppBrand.primaryRed,
    secondary: AppBrand.coffeeBrown,
    surface: AppBrand.cream,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppBrand.cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppBrand.primaryRed,
      foregroundColor: Colors.white,
      centerTitle: true,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppBrand.coffeeBrown,
      foregroundColor: Colors.white,
    ),
  );
}
