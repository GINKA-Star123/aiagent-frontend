import 'package:flutter/material.dart';

/// Ling Agent's visual language.
///
/// One quiet paper surface, ink typography, a single cinnabar accent, and a
/// muted sage for secondary states. No gradients, glow, or decorative neon.
class AppTheme {
  const AppTheme._();

  static const Color ink = Color(0xFF202421);
  static const Color paper = Color(0xFFF5F2EC);
  static const Color surface = Color(0xFFFFFDF8);
  static const Color cinnabar = Color(0xFFB23A32);
  static const Color sage = Color(0xFF6E7F72);
  static const Color line = Color(0xFFE2DDD3);
  static const Color muted = Color(0xFF767A72);
  static const Color soft = Color(0xFFEDE9E1);
  static const Color danger = Color(0xFFB3261E);

  static const Color seedColor = cinnabar;
  static const Color pageBackground = paper;

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: cinnabar,
            brightness: Brightness.light,
          ).copyWith(
            primary: cinnabar,
            onPrimary: Colors.white,
            secondary: sage,
            onSecondary: Colors.white,
            surface: surface,
            onSurface: ink,
            error: danger,
            outline: line,
            outlineVariant: line,
          ),
    );

    final textTheme = base.textTheme
        .apply(bodyColor: ink, displayColor: ink)
        .copyWith(
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontSize: 24,
            height: 1.2,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontSize: 19,
            height: 1.3,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.15,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(
            fontSize: 14.5,
            height: 1.5,
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        );

    return base.copyWith(
      scaffoldBackgroundColor: paper,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: paper,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: line,
        thickness: 0.8,
        space: 0.8,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        labelStyle: const TextStyle(color: muted, fontSize: 14),
        helperStyle: const TextStyle(color: muted, fontSize: 12, height: 1.3),
        hintStyle: const TextStyle(color: muted, fontSize: 14),
        prefixIconColor: muted,
        suffixIconColor: muted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cinnabar, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: danger, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: danger, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(44, 44),
          backgroundColor: cinnabar,
          foregroundColor: Colors.white,
          disabledBackgroundColor: soft,
          disabledForegroundColor: muted,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 44),
          foregroundColor: ink,
          side: const BorderSide(color: line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cinnabar,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: surface,
        side: const BorderSide(color: line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        labelStyle: const TextStyle(color: ink, fontSize: 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      ),
      iconTheme: const IconThemeData(color: muted),
      splashColor: cinnabar.withValues(alpha: 0.06),
      highlightColor: cinnabar.withValues(alpha: 0.04),
    );
  }
}
