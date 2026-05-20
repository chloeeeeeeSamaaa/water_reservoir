import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  // ─── Core Brand Colors ────────────────────────────────────────
  static const Color primary       = Color(0xFF1565C0);
  static const Color primaryDark   = Color(0xFF0D47A1);
  static const Color primaryDeep   = Color(0xFF0A2D6E);
  static const Color primaryLight  = Color(0xFF1976D2);
  static const Color accent        = Color(0xFF42A5F5);

  // ─── Background Colors ────────────────────────────────────────
  static const Color background    = Color(0xFFF0F4FF);
  static const Color surface       = Color(0xFFFFFFFF);
  static const Color cardBorder    = Color(0xFFE3EAFF);
  static const Color inputFill     = Color(0xFFF0F4FF);

  // ─── Status Colors ────────────────────────────────────────────
  static const Color safe          = Color(0xFF2E7D32);
  static const Color safeLight     = Color(0xFF69F0AE);
  static const Color safeBg        = Color(0xFFE8F5E9);
  static const Color unsafe        = Color(0xFFC62828);
  static const Color unsafeLight   = Color(0xFFFF5252);
  static const Color unsafeBg      = Color(0xFFFFEBEE);

  // ─── Text Colors ─────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFF1A237E);
  static const Color textSecondary = Color(0xFF546E7A);
  static const Color textHint      = Color(0xFF90A4AE);
  static const Color textOnDark    = Color(0xFFFFFFFF);
  static const Color textOnDarkMuted = Color(0xB3FFFFFF);

  // ─── Metric Icon Backgrounds ──────────────────────────────────
  static const Color phIconBg      = Color(0xFFE3F2FD);
  static const Color turbIconBg    = Color(0xFFE8F5E9);
  static const Color tempIconBg    = Color(0xFFFFF3E0);
  static const Color tempWarn      = Color(0xFFFF7043);

  // ─── Theme Data ───────────────────────────────────────────────
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: accent,
        surface: surface,
      ),
      scaffoldBackgroundColor: background,

      // ── AppBar ──
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryDark,
        foregroundColor: textOnDark,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
      ),

      // ── Cards ──
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: cardBorder, width: 1),
        ),
        color: surface,
        margin: EdgeInsets.zero,
      ),

      // ── Elevated Button ──
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 54),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ),

      // ── Outlined Button ──
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 54),
          foregroundColor: primary,
          side: const BorderSide(color: cardBorder, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // ── Input Fields ──
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        labelStyle: const TextStyle(
          color: textSecondary,
          fontSize: 14,
        ),
        hintStyle: TextStyle(
          color: textHint,
          fontSize: 14,
        ),
        helperStyle: TextStyle(
          color: textHint,
          fontSize: 11,
        ),
        prefixIconColor: primary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: cardBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: unsafe, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: unsafe, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
      ),

      // ── Tab Bar ──
      tabBarTheme: TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white.withOpacity(0.55),
        indicatorColor: Colors.white,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        dividerColor: Colors.transparent,
      ),

      // ── SnackBar ──
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}