import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ── Primary ───────────────────────────────────
  static const Color primary            = Color(0xFF0058BC);
  static const Color primaryContainer   = Color(0xFF0070EB);
  static const Color onPrimary          = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFFFEFCFF);
  static const Color inversePrimary     = Color(0xFFADC6FF);
  static const Color primaryFixed       = Color(0xFFD8E2FF);
  static const Color primaryFixedDim    = Color(0xFFADC6FF);

  // ── Secondary ─────────────────────────────────
  static const Color secondary            = Color(0xFF4E5F7E);
  static const Color onSecondary          = Color(0xFFFFFFFF);
  static const Color secondaryContainer   = Color(0xFFCADAFF);
  static const Color onSecondaryContainer = Color(0xFF4F5F7F);

  // ── Tertiary ──────────────────────────────────
  static const Color tertiary            = Color(0xFF4E5E68);
  static const Color onTertiary          = Color(0xFFFFFFFF);
  static const Color tertiaryContainer   = Color(0xFF667781);
  static const Color onTertiaryContainer = Color(0xFFFBFCFF);

  // ── Error ─────────────────────────────────────
  static const Color error            = Color(0xFFBA1A1A);
  static const Color onError          = Color(0xFFFFFFFF);
  static const Color errorContainer   = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // ── Surface ───────────────────────────────────
  static const Color surface               = Color(0xFFF7F9FB);
  static const Color surfaceDim            = Color(0xFFD8DADC);
  static const Color surfaceBright         = Color(0xFFF7F9FB);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow   = Color(0xFFF2F4F6);
  static const Color surfaceContainer      = Color(0xFFECEEF0);
  static const Color surfaceContainerHigh  = Color(0xFFE6E8EA);
  static const Color surfaceContainerHighest = Color(0xFFE0E3E5);
  static const Color onSurface             = Color(0xFF191C1E);
  static const Color onSurfaceVariant      = Color(0xFF414755);
  static const Color inverseSurface        = Color(0xFF2D3133);
  static const Color inverseOnSurface      = Color(0xFFEFF1F3);
  static const Color surfaceTint           = Color(0xFF005BC1);

  // ── Outline ───────────────────────────────────
  static const Color outline        = Color(0xFF717786);
  static const Color outlineVariant = Color(0xFFC1C6D7);

  // ── Semantic ──────────────────────────────────
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF9A825);
  static const Color info    = Color(0xFF0288D1);
}

class AppTheme {
  static ThemeData get lightTheme {
    final textTheme = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      colorScheme: const ColorScheme.light(
        primary:               AppColors.primary,
        primaryContainer:      AppColors.primaryContainer,
        onPrimary:             AppColors.onPrimary,
        onPrimaryContainer:    AppColors.onPrimaryContainer,
        secondary:             AppColors.secondary,
        secondaryContainer:    AppColors.secondaryContainer,
        onSecondary:           AppColors.onSecondary,
        onSecondaryContainer:  AppColors.onSecondaryContainer,
        tertiary:              AppColors.tertiary,
        tertiaryContainer:     AppColors.tertiaryContainer,
        onTertiary:            AppColors.onTertiary,
        onTertiaryContainer:   AppColors.onTertiaryContainer,
        error:                 AppColors.error,
        errorContainer:        AppColors.errorContainer,
        onError:               AppColors.onError,
        onErrorContainer:      AppColors.onErrorContainer,
        surface:               AppColors.surface,
        onSurface:             AppColors.onSurface,
        onSurfaceVariant:      AppColors.onSurfaceVariant,
        inverseSurface:        AppColors.inverseSurface,
        onInverseSurface:      AppColors.inverseOnSurface,
        inversePrimary:        AppColors.inversePrimary,
        outline:               AppColors.outline,
        outlineVariant:        AppColors.outlineVariant,
        surfaceContainerHighest: AppColors.surfaceContainerHighest,
        surfaceTint:           AppColors.surfaceTint,
      ),

      textTheme: textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(
          fontSize: 32, fontWeight: FontWeight.w700,
          letterSpacing: -0.5, height: 1.25,
          color: AppColors.onSurface,
        ),
        headlineLarge: textTheme.headlineLarge?.copyWith(
          fontSize: 24, fontWeight: FontWeight.w700,
          height: 1.33, color: AppColors.onSurface,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontSize: 20, fontWeight: FontWeight.w600,
          height: 1.4, color: AppColors.onSurface,
        ),
        headlineSmall: textTheme.headlineSmall?.copyWith(
          fontSize: 18, fontWeight: FontWeight.w600,
          height: 1.33, color: AppColors.onSurface,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(
          fontSize: 16, fontWeight: FontWeight.w400,
          height: 1.5, color: AppColors.onSurface,
        ),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          fontSize: 14, fontWeight: FontWeight.w400,
          height: 1.43, color: AppColors.onSurface,
        ),
        bodySmall: textTheme.bodySmall?.copyWith(
          fontSize: 12, fontWeight: FontWeight.w400,
          height: 1.33, color: AppColors.onSurfaceVariant,
        ),
        labelLarge: textTheme.labelLarge?.copyWith(
          fontSize: 14, fontWeight: FontWeight.w600,
          letterSpacing: 0.1, height: 1.43,
          color: AppColors.onSurface,
        ),
        labelSmall: textTheme.labelSmall?.copyWith(
          fontSize: 12, fontWeight: FontWeight.w500,
          height: 1.33, color: AppColors.onSurfaceVariant,
        ),
      ),

      scaffoldBackgroundColor: AppColors.surface,

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surfaceContainerLowest,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 20, fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
        ),
      ),

      cardTheme: CardThemeData(
        color: AppColors.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.outlineVariant, width: 0.5),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14, fontWeight: FontWeight.w600,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14, fontWeight: FontWeight.w600,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14, fontWeight: FontWeight.w600,
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        labelStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.onSurfaceVariant, fontSize: 14,
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.outline, fontSize: 14,
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surfaceContainerLowest,
        indicatorColor: AppColors.primaryFixed,
        labelTextStyle: WidgetStatePropertyAll(
          GoogleFonts.plusJakartaSans(
            fontSize: 12, fontWeight: FontWeight.w600,
          ),
        ),
        elevation: 3,
        height: 72,
      ),

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceContainerLow,
        selectedColor: AppColors.primaryFixed,
        labelStyle: GoogleFonts.plusJakartaSans(fontSize: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        side: const BorderSide(color: AppColors.outlineVariant, width: 0.5),
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.outlineVariant,
        thickness: 0.5,
        space: 0,
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
