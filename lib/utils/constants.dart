import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'FORGE Fitness';
  static const String appSubtitle = 'Workout Generator';

  static const List<Map<String, String>> muscleGroups = [
    {'id': 'chest', 'label': 'Chest'},
    {'id': 'back', 'label': 'Back'},
    {'id': 'legs', 'label': 'Legs'},
    {'id': 'shoulders', 'label': 'Shoulders'},
    {'id': 'arms', 'label': 'Arms'},
    {'id': 'core', 'label': 'Core'},
  ];

  static const List<Map<String, String>> durations = [
    {'value': '30', 'label': '30 min'},
    {'value': '45', 'label': '45 min'},
    {'value': '60', 'label': '60 min'},
  ];

  static const List<Map<String, dynamic>> intensities = [
    {'value': 'low', 'label': 'Light', 'color': 'accent'},
    {'value': 'medium', 'label': 'Medium', 'color': 'primary'},
    {'value': 'high', 'label': 'Intense', 'color': 'destructive'},
  ];

  static const List<String> equipmentOptions = [
    'Bodyweight',
    'Dumbbells',
    'Barbell',
    'Pull-up Bar',
    'Cable Machine',
    'Machine',
    'Resistance Bands',
    'Kettlebell',
  ];
}

class AppTheme {
  // Colors matching the design
  static const Color background = Color(0xFF141414);
  static const Color foreground = Color(0xFFFAFAFA);
  static const Color card = Color(0xFF1E1E1E);
  static const Color cardForeground = Color(0xFFFAFAFA);
  static const Color primary = Color(0xFFF59E0B); // Orange/amber
  static const Color primaryForeground = Color(0xFF141414);
  static const Color secondary = Color(0xFF262626);
  static const Color secondaryForeground = Color(0xFFFAFAFA);
  static const Color muted = Color(0xFF333333);
  static const Color mutedForeground = Color(0xFF999999);
  static const Color accent = Color(0xFF22C55E); // Green
  static const Color accentForeground = Color(0xFF141414);
  static const Color destructive = Color(0xFFEF4444); // Red for intense
  static const Color border = Color(0xFF383838);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primary,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: accent,
        surface: card,
        error: destructive,
        onPrimary: primaryForeground,
        onSecondary: accentForeground,
        onSurface: cardForeground,
      ),
      cardTheme: const CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: foreground,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: primaryForeground,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: foreground,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: foreground,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: foreground,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: foreground,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: foreground,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: mutedForeground,
        ),
      ),
    );
  }
}
