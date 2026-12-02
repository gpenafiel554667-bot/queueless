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

/// Semantic colors that change with the selected theme.
@immutable
class QueueLessColors extends ThemeExtension<QueueLessColors> {
  const QueueLessColors({
    required this.surface,
    required this.surfaceRaised,
    required this.background,
    required this.ink,
    required this.muted,
    required this.placeholder,
    required this.border,
    required this.primary,
    required this.primaryDark,
    required this.primarySoft,
    required this.onPrimary,
    required this.overlay,
    required this.onOverlay,
    required this.danger,
    required this.dangerSoft,
    required this.waitingBackground,
    required this.waitingForeground,
    required this.calledBackground,
    required this.calledForeground,
    required this.doneBackground,
    required this.doneForeground,
  });

  final Color surface,
      surfaceRaised,
      background,
      ink,
      muted,
      placeholder,
      border;
  final Color primary, primaryDark, primarySoft, onPrimary, overlay, onOverlay;
  final Color danger, dangerSoft;
  final Color waitingBackground, waitingForeground;
  final Color calledBackground, calledForeground;
  final Color doneBackground, doneForeground;

  static const light = QueueLessColors(
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    background: Color(0xFFF3F5F9),
    ink: Color(0xFF0B1020),
    muted: Color(0xFF5A6478),
    placeholder: Color(0xFF64748B),
    border: Color(0xFFE3E7EF),
    primary: Color(0xFF1F4FFF),
    primaryDark: Color(0xFF1237B8),
    primarySoft: Color(0xFFE0E8FF),
    onPrimary: Color(0xFFFFFFFF),
    overlay: Color(0xFF0B1020),
    onOverlay: Color(0xFFFFFFFF),
    danger: Color(0xFF991B1B),
    dangerSoft: Color(0xFFFEE2E2),
    waitingBackground: Color(0xFFFEF3C7),
    waitingForeground: Color(0xFF92400E),
    calledBackground: Color(0xFFDCFCE7),
    calledForeground: Color(0xFF166534),
    doneBackground: Color(0xFFE8EBF1),
    doneForeground: Color(0xFF334155),
  );

  static const dark = QueueLessColors(
    surface: Color(0xFF111827),
    surfaceRaised: Color(0xFF1F2937),
    background: Color(0xFF0B1220),
    ink: Color(0xFFF3F4F6),
    muted: Color(0xFFB6C0D0),
    placeholder: Color(0xFFB6C0D0),
    border: Color(0xFF374151),
    primary: Color(0xFF8AA4FF),
    primaryDark: Color(0xFFB7C6FF),
    primarySoft: Color(0xFF26365F),
    onPrimary: Color(0xFF08122E),
    overlay: Color(0xFF0B1020),
    onOverlay: Color(0xFFFFFFFF),
    danger: Color(0xFFFCA5A5),
    dangerSoft: Color(0xFF4C2228),
    waitingBackground: Color(0xFF4A3918),
    waitingForeground: Color(0xFFFDE68A),
    calledBackground: Color(0xFF173B2C),
    calledForeground: Color(0xFF86EFAC),
    doneBackground: Color(0xFF303A49),
    doneForeground: Color(0xFFD1D9E6),
  );

  @override
  QueueLessColors copyWith({
    Color? surface,
    Color? surfaceRaised,
    Color? background,
    Color? ink,
    Color? muted,
    Color? placeholder,
    Color? border,
    Color? primary,
    Color? primaryDark,
    Color? primarySoft,
    Color? onPrimary,
    Color? overlay,
    Color? onOverlay,
    Color? danger,
    Color? dangerSoft,
    Color? waitingBackground,
    Color? waitingForeground,
    Color? calledBackground,
    Color? calledForeground,
    Color? doneBackground,
    Color? doneForeground,
  }) => QueueLessColors(
    surface: surface ?? this.surface,
    surfaceRaised: surfaceRaised ?? this.surfaceRaised,
    background: background ?? this.background,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    placeholder: placeholder ?? this.placeholder,
    border: border ?? this.border,
    primary: primary ?? this.primary,
    primaryDark: primaryDark ?? this.primaryDark,
    primarySoft: primarySoft ?? this.primarySoft,
    onPrimary: onPrimary ?? this.onPrimary,
    overlay: overlay ?? this.overlay,
    onOverlay: onOverlay ?? this.onOverlay,
    danger: danger ?? this.danger,
    dangerSoft: dangerSoft ?? this.dangerSoft,
    waitingBackground: waitingBackground ?? this.waitingBackground,
    waitingForeground: waitingForeground ?? this.waitingForeground,
    calledBackground: calledBackground ?? this.calledBackground,
    calledForeground: calledForeground ?? this.calledForeground,
    doneBackground: doneBackground ?? this.doneBackground,
    doneForeground: doneForeground ?? this.doneForeground,
  );

  @override
  QueueLessColors lerp(ThemeExtension<QueueLessColors>? other, double t) {
    if (other is! QueueLessColors) return this;
    return QueueLessColors(
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      background: Color.lerp(background, other.background, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      placeholder: Color.lerp(placeholder, other.placeholder, t)!,
      border: Color.lerp(border, other.border, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
      onOverlay: Color.lerp(onOverlay, other.onOverlay, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      waitingBackground: Color.lerp(
        waitingBackground,
        other.waitingBackground,
        t,
      )!,
      waitingForeground: Color.lerp(
        waitingForeground,
        other.waitingForeground,
        t,
      )!,
      calledBackground: Color.lerp(
        calledBackground,
        other.calledBackground,
        t,
      )!,
      calledForeground: Color.lerp(
        calledForeground,
        other.calledForeground,
        t,
      )!,
      doneBackground: Color.lerp(doneBackground, other.doneBackground, t)!,
      doneForeground: Color.lerp(doneForeground, other.doneForeground, t)!,
    );
  }
}

extension QueueLessColorContext on BuildContext {
  QueueLessColors get queueLessColors =>
      Theme.of(this).extension<QueueLessColors>() ?? QueueLessColors.light;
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
  static const subtitle = TextStyle(fontSize: 16, height: 1.4);
  static const caption = TextStyle(fontSize: 13);
}

ThemeData buildTheme({Brightness brightness = Brightness.light}) {
  final tokens = brightness == Brightness.dark
      ? QueueLessColors.dark
      : QueueLessColors.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.blue,
        primary: AppColors.blue,
        brightness: brightness,
      ).copyWith(
        primary: tokens.primary,
        onPrimary: tokens.onPrimary,
        surface: tokens.surface,
        onSurface: tokens.ink,
        onSurfaceVariant: tokens.muted,
        outlineVariant: tokens.border,
        secondaryContainer: tokens.primarySoft,
      );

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
    scaffoldBackgroundColor: tokens.background,
    colorScheme: scheme,
    extensions: [tokens],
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
        foregroundColor: tokens.ink,
        side: BorderSide(color: tokens.border, width: 1.5),
        shape: round(16),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: tokens.primary,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: tokens.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: tokens.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: tokens.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: tokens.primarySoft,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => GoogleFonts.spaceGrotesk(
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? tokens.primary
              : tokens.muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? tokens.primary
              : tokens.muted,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: brightness == Brightness.dark
          ? tokens.surfaceRaised
          : tokens.ink,
      contentTextStyle: GoogleFonts.spaceGrotesk(
        color: brightness == Brightness.dark ? tokens.ink : Colors.white,
        fontSize: 14,
      ),
      shape: round(14),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: tokens.primary),
    checkboxTheme: CheckboxThemeData(
      shape: round(6),
      side: BorderSide(color: tokens.border, width: 1.5),
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: tokens.primary),
  );
}
