import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Core Color Palette: Black + Yellow + White ──────────────
  static const Color primary      = Color(0xFF1A1A1A);   // Near-black
  static const Color primaryDark  = Color(0xFF000000);   // Pure black
  static const Color accent       = Color(0xFFFFD600);   // Vivid yellow
  static const Color accentLight  = Color(0xFFFFF9C4);   // Pale yellow
  static const Color accentDark   = Color(0xFFF9A825);   // Amber yellow
  static const Color lightPurple  = Color(0xFFF5F5F5);   // Light grey (replaces purple tint)
  static const Color cardBg       = Color(0xFFFFFFFF);   // White
  static const Color bgGrey       = Color(0xFFF2F2F2);   // Very light grey
  static const Color textDark     = Color(0xFF1A1A1A);   // Near-black
  static const Color textGrey     = Color(0xFF555555);   // Mid grey
  static const Color borderColor  = Color(0xFFDDDDDD);   // Light grey border

  // ── Treatment Colors ───────────────────────────────────────
  static Color treatmentColor(String t) {
    switch (t) {
      case 'Apexogenesis':         return const Color(0xFF2E7D32);
      case 'Revascularization':    return const Color(0xFF1565C0);
      case 'Apexification':        return const Color(0xFFE65100);
      case 'Root Canal Treatment': return const Color(0xFFC62828);
      case 'Specialist Referral':  return const Color(0xFF4A148C);
      default: return primary;
    }
  }

  static IconData treatmentIcon(String t) {
    switch (t) {
      case 'Apexogenesis':         return Icons.eco_rounded;
      case 'Revascularization':    return Icons.water_drop_rounded;
      case 'Apexification':        return Icons.shield_rounded;
      case 'Root Canal Treatment': return Icons.build_circle_rounded;
      case 'Specialist Referral':  return Icons.person_pin_rounded;
      default: return Icons.medical_services_rounded;
    }
  }

  // ── Gradients ──────────────────────────────────────────────
  static const BoxDecoration splashGradient = BoxDecoration(
    gradient: LinearGradient(
      colors: [Color(0xFF0D0D0D), Color(0xFF1A1A1A), Color(0xFF2D2D2D)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static BoxDecoration get headerGradient => BoxDecoration(
    gradient: const LinearGradient(
      colors: [Color(0xFF1A1A1A), Color(0xFF2D2D2D)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(20),
  );

  static BoxDecoration get pageBackground => const BoxDecoration(
    gradient: LinearGradient(
      colors: [Color(0xFFF8F8F8), Color(0xFFF2F2F2), Colors.white],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
  );

  // ── Shadows ────────────────────────────────────────────────
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.10),
      blurRadius: 24,
      offset: const Offset(0, 6),
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 48,
      offset: const Offset(0, 12),
    ),
  ];

  static List<BoxShadow> get logoShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.25),
      blurRadius: 32,
      offset: const Offset(0, 10),
      spreadRadius: 2,
    ),
  ];

  static List<BoxShadow> get buttonShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.30),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];

  // ── Max width for centering on web ─────────────────────────
  static const double maxFormWidth = 480.0;

  // ── Full ThemeData ─────────────────────────────────────────
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
    ),
    primaryColor: primary,
    scaffoldBackgroundColor: bgGrey,
    textTheme: GoogleFonts.plusJakartaSansTextTheme(),

    appBarTheme: AppBarTheme(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        letterSpacing: 0.2,
      ),
      iconTheme: const IconThemeData(color: Colors.white),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 0,
        textStyle: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primary,
        minimumSize: const Size(double.infinity, 52),
        side: const BorderSide(color: primary, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18, vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDDDDDD), width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDDDDDD), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF1A1A1A), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
      labelStyle: GoogleFonts.plusJakartaSans(
          color: Color(0xFF555555), fontSize: 15),
      hintStyle: GoogleFonts.plusJakartaSans(
          color: Color(0xFF9CA3AF), fontSize: 15),
      prefixIconColor: primary,
      suffixIconColor: const Color(0xFF555555),
    ),
  );
}
