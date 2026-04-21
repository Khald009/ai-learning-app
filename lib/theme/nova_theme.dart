import 'package:flutter/material.dart';

class NovaColors {
  static const Color background = Color(0xFF060912);
  static const Color surface = Color(0xFF0C1221);
  static const Color surfaceContainerLow = Color(0x0DFFFFFF); // 5% White
  static const Color surfaceContainerHigh = Color(0x1AFFFFFF); // 10% White
  static const Color accentLavender = Color(0xFFB5B2FF);
  static const Color accentPurple = Color(0xFF6E62E5);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF7C8396);
  static const Color glowColor = Color(0x33B5B2FF);
}

class NovaTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: NovaColors.background,
      colorScheme: const ColorScheme.dark(
        surface: NovaColors.surface,
        primary: NovaColors.accentLavender,
        secondary: NovaColors.accentPurple,
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: NovaColors.textPrimary,
          letterSpacing: -0.5,
        ),
        titleMedium: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: NovaColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: NovaColors.textSecondary,
        ),
      ),
    );
  }

  // Tonal layering decoration helper
  static BoxDecoration tonalDecoration({double opacity = 0.05}) {
    return BoxDecoration(
      color: Colors.white.withOpacity(opacity),
      borderRadius: BorderRadius.circular(24),
      // NO 1px borders as per user request
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.2),
          blurRadius: 40,
          offset: const Offset(0, 20),
        ),
      ],
    );
  }

  // Glassmorphism decoration helper
  static BoxDecoration glassDecoration() {
    return BoxDecoration(
      color: NovaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(28),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.15),
          blurRadius: 30,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }
}
