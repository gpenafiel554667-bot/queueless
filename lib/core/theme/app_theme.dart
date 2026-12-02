import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// A quiet fade and short horizontal slide for app pages.
class QueueLessPageTransitionsBuilder extends PageTransitionsBuilder {
  const QueueLessPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.of(context).disableAnimations) return child;

    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.04, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

class AppColors {
  static const blue = Color(0xFF1F4FFF);
  static const blueDark = Color(0xFF1237B8);
  static const blueSoft = Color(0xFFE0E8FF);
  static const ink = Color(0xFF0B1020);
  static const bg = Color(0xFFF3F5F9);
  static const line = Color(0xFFE3E7EF);
  static const muted = Color(0xFF5A6478);
  static const waitingBg = Color(0xFFFEF3C7), waitingFg = Color(0xFF92400E);
  static const calledBg = Color(0xFFDCFCE7), calledFg = Color(0xFF166534);
  static const doneBg = Color(0xFFE8EBF1), doneFg = Color(0xFF334155);
  static const skippedBg = Color(0xFFFEE2E2), skippedFg = Color(0xFF991B1B);
}

/// Shared text styles, so screens look consistent.
class AppText {
  const AppText._();

  static const title = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    height: 1.15,
  );
  static const heading = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );
  static const subtitle = TextStyle(
    fontSize: 16,
    color: AppColors.muted,
    height: 1.4,
  );
  static const caption = TextStyle(fontSize: 13, color: AppColors.muted);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.blue,
    primary: AppColors.blue,
  ).copyWith(onSurface: AppColors.ink);

  RoundedRectangleBorder round(double r) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));

  return ThemeData(
    useMaterial3: true,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: QueueLessPageTransitionsBuilder(),
        TargetPlatform.iOS: QueueLessPageTransitionsBuilder(),
        TargetPlatform.linux: QueueLessPageTransitionsBuilder(),
        TargetPlatform.macOS: QueueLessPageTransitionsBuilder(),
        TargetPlatform.windows: QueueLessPageTransitionsBuilder(),
        TargetPlatform.fuchsia: QueueLessPageTransitionsBuilder(),
      },
    ),
    fontFamily: GoogleFonts.spaceGrotesk().fontFamily,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: scheme,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: round(16),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
        shape: round(16),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.blue,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.blueSoft,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => GoogleFonts.spaceGrotesk(
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? AppColors.blue
              : AppColors.muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.blue
              : AppColors.muted,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: GoogleFonts.spaceGrotesk(
        color: Colors.white,
        fontSize: 14,
      ),
      shape: round(14),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.blue,
    ),
    checkboxTheme: CheckboxThemeData(
      shape: round(6),
      side: const BorderSide(color: Color(0xFF94A3B8), width: 1.5),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.blue,
    ),
  );
}
