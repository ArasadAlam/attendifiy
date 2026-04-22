import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary = Color(0xFF4F46E5); // vibrant indigo (more energetic)
  static const secondary = Color(0xFF06B6D4); // cyan (modern & fresh)

  // ✨ NEW BACKGROUND (warm & inviting)
  // static const background = Color(0xFFFEF9F0); // warm cream/off-white (more inviting than bluish gray)
  // Alternative background options:
  // static const background = Color(0xFFF8FAFC);   // ultra-light cool gray (clean & minimal)
  // static const background = Color(0xFFFDF8F3);   // soft peach (warm & friendly)
  static const background = Color(0xFFFFFFFF); // white

  // 🌿 Status Colors (more refined)
  static const success = Color(0xFF10B981); // emerald green (softer, modern)
  static const warning = Color(0xFFF59E0B); // amber (kept as is, it's good)
  static const danger = Color(0xFFEF4444); // vibrant red (clear attention)

  // 🧾 Text Colors (better hierarchy)
  static const textPrimary = Color(0xFF111827); // almost black (excellent readability)
  static const textSecondary = Color(0xFF6B7280); // medium gray (good contrast)
  static const textTertiary = Color(0xFF9CA3AF); // light gray (for hints & placeholders)

  // ✨ Additional accent colors for variety
  static const accentPurple = Color(0xFF8B5CF6); // purple (for highlights)
  static const accentPink = Color(0xFFEC489A); // pink (for special elements)
  static const cardBackground = Color(0xFFFFFFFF); // pure white cards for contrast

  static const border = Color(0xFFE2E8F0); // soft gray border

  /////////////////////////////////////////////////////////////////////////////////////////////////////

  // static const primary = Color(0xFF6366F1); // softer indigo (less harsh)
  // static const secondary = Color(0xFF2DD4BF); // fresh teal (more vibrant)
  //
  // // ✨ NEW BACKGROUND (light gradient feel)
  // static const background = Color(0xFFF1F5F9); // soft bluish gray (better than pure gray)
  //
  // // 🌿 Status Colors (slightly toned down)
  // static const success = Color(0xFF16A34A);
  // static const warning = Color(0xFFF59E0B);
  // static const danger = Color(0xFFDC2626);
  //
  // // 🧾 Text Colors (improved contrast)
  // static const textPrimary = Color(0xFF0B1220); // deeper for readability
  // static const textSecondary = Color(0xFF6B7280);

  /////////////////////////////////////////////////////////////////////////////////////////////////////

  // static const primary = Color(0xFF4F46E5);
  // static const secondary = Color(0xFF14B8A6);
  // static const background = Color(0xFFF8FAFC);
  //
  // static const success = Color(0xFF22C55E);
  // static const warning = Color(0xFFF59E0B);
  // static const danger = Color(0xFFEF4444);
  //
  // static const textPrimary = Color(0xFF0F172A);
  // static const textSecondary = Color(0xFF64748B);
}

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: AppColors.background,
    primaryColor: AppColors.primary,
    useMaterial3: true,

    textTheme: GoogleFonts.interTextTheme(),

    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: AppColors.textPrimary,
    ),

    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,

      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),

      // 🔹 Default Border (light)
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: AppColors.border, // 👈 light border
          width: 1,
        ),
      ),

      // 🔹 Enabled Border
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border, width: 1),
      ),

      // 🔹 Focused Border (highlight)
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),

      // 🔹 Error Border
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.danger, width: 1),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.danger, width: 1.5),
      ),

      // 🔹 Label Style
      labelStyle: TextStyle(color: AppColors.textSecondary, fontSize: 14),

      // 🔹 Hint Style
      hintStyle: TextStyle(color: AppColors.textSecondary.withOpacity(0.7), fontSize: 14),
    ),
  );
}
