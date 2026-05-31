import 'package:flutter/material.dart';

class AppTheme {
  // Theme colors
  static const Color obsidianBg = Color(0xFF0D111A);
  static const Color cardBg = Color(0x60161F30);
  static const Color cardBorderColor = Color(0x3000FFD1);

  static const Color neonTeal = Color(0xFF00E5FF);
  static const Color royalIndigo = Color(0xFF7C4DFF);
  static const Color deepAmber = Color(0xFFFFA000);
  static const Color cyberPink = Color(0xFFFF4081);

  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: obsidianBg,
      primaryColor: neonTeal,
      colorScheme: const ColorScheme.dark(
        primary: neonTeal,
        secondary: royalIndigo,
        surface: cardBg,
        error: cyberPink,
      ),

      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.2,
        ),
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textSecondary),
      ),
    );
  }

  // Visual gradients for cards and panels
  static const LinearGradient neonGradient = LinearGradient(
    colors: [neonTeal, royalIndigo],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient syncPendingGradient = LinearGradient(
    colors: [deepAmber, Color(0xFFFF6D00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient syncedGradient = LinearGradient(
    colors: [Color(0xFF00E676), Color(0xFF00B0FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Box shadow for glowing elements
  static List<BoxShadow> neonGlow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.3),
      blurRadius: 12,
      spreadRadius: 2,
    ),
  ];
}
