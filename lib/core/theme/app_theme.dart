import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const blue = Color(0xFF1F4FFF);
  static const ink = Color(0xFF0B1020);
  static const bg = Color(0xFFF3F5F9);
  static const muted = Color(0xFF5A6478);
  static const waitingBg = Color(0xFFFEF3C7), waitingFg = Color(0xFF92400E);
  static const calledBg = Color(0xFFDCFCE7), calledFg = Color(0xFF166534);
  static const doneBg = Color(0xFFE8EBF1), doneFg = Color(0xFF334155);
  static const skippedBg = Color(0xFFFEE2E2), skippedFg = Color(0xFF991B1B);
}

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.blue, primary: AppColors.blue),
            fontFamily: GoogleFonts.spaceGrotesk().fontFamily,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          textStyle:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );