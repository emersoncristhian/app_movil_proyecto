import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color background = Color(0xFF06070A);
  static const Color surfaceCard = Color(0xFF141821);
  static const Color surfaceInput = Color(0xFF10131A);
  static const Color surfaceDark = Color(0xFF0E1117);
  static const Color cardBorder = Color(0xFF242A35);
  static const Color cardBorderLight = Color(0xFF2E3644);

  // Brand Accent (Orange)
  static const Color accentOrange = Color(0xFFFF8A0A);
  static const Color accentOrangeLight = Color(0xFFFF9D0A);
  static const Color accentOrangeDark = Color(0xFFFF5E00);

  // Status colors
  static const Color statusGreen = Color(0xFF34D399); // Al día
  static const Color statusYellow = Color(0xFFFBBF24); // Revisión cercana
  static const Color statusRed = Color(0xFFEF4444); // Vencido
  static const Color statusBlue = Color(0xFF3B82F6); // Info / Ubicación

  // Text
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA6ADB9);
  static const Color textMuted = Color(0xFF6B7280);

  // Gradients
  static const LinearGradient orangeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentOrangeLight, accentOrangeDark],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1B1F29), Color(0xFF13161D)],
  );

  static const LinearGradient amberCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x33FBBF24), Color(0x0DFF7A0A)],
  );
}

class AppTheme {
  static ThemeData get darkTheme {
    final textTheme = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.accentOrange,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accentOrange,
        secondary: AppColors.accentOrangeDark,
        surface: AppColors.surfaceCard,
        error: AppColors.statusRed,
      ),
      textTheme: textTheme.apply(
        bodyColor: AppColors.textWhite,
        displayColor: AppColors.textWhite,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.textWhite),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceInput,
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.accentOrange, width: 1.5),
        ),
      ),
    );
  }
}
