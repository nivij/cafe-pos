import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  // Base surfaces
  static const bg         = Color(0xFF0A0A0F);
  static const surface    = Color(0xFF13131A);
  static const surfaceAlt = Color(0xFF1C1C26);
  static const border     = Color(0xFF2A2A3A);

  // Accent — warm amber/gold
  static const accent        = Color(0xFFFFB020);
  static const accentDim     = Color(0xFF2E2410);
  static const accentSurface = Color(0xFF1E1A0E);

  // Semantic
  static const success    = Color(0xFF22C55E);
  static const successDim = Color(0xFF0D2818);
  static const danger     = Color(0xFFEF4444);
  static const dangerDim  = Color(0xFF2A1010);
  static const warning    = Color(0xFFF59E0B);
  static const warningDim = Color(0xFF271E08);
  static const info       = Color(0xFF3B82F6);
  static const infoDim    = Color(0xFF0D1A35);

  // Text
  static const textPrimary   = Color(0xFFF0F0F5);
  static const textSecondary = Color(0xFF8888AA);
  static const textMuted     = Color(0xFF444460);
}

class AppTheme {
  static ThemeData darkTheme = ThemeData.dark().copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    primaryColor: AppColors.accent,

    colorScheme: const ColorScheme.dark(
      primary:   AppColors.accent,
      secondary: AppColors.success,
      surface:   AppColors.surface,
      error:     AppColors.danger,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      elevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      titleTextStyle: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      iconTheme: IconThemeData(color: AppColors.textPrimary),
    ),

    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.black,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
          letterSpacing: 0.2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceAlt,
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      hintStyle: const TextStyle(color: AppColors.textMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),

    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 0,
    ),

    listTileTheme: const ListTileThemeData(
      iconColor: AppColors.textSecondary,
      textColor: AppColors.textPrimary,
    ),

    popupMenuTheme: const PopupMenuThemeData(
      color: AppColors.surfaceAlt,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: AppColors.border),
      ),
    ),

    textTheme: const TextTheme(
      displayLarge: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, letterSpacing: -1.0),
      displayMedium: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, letterSpacing: -0.5),
      titleLarge:   TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 18, letterSpacing: -0.3),
      titleMedium:  TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 15),
      titleSmall:   TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500, fontSize: 13),
      bodyLarge:    TextStyle(color: AppColors.textPrimary, fontSize: 15),
      bodyMedium:   TextStyle(color: AppColors.textSecondary, fontSize: 13),
      labelLarge:   TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 14),
      labelSmall:   TextStyle(color: AppColors.textMuted, fontSize: 11, letterSpacing: 0.8),
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surfaceAlt,
      contentTextStyle: const TextStyle(color: AppColors.textPrimary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
