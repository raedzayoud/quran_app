import 'package:flutter/material.dart';

import '../../features/settings/domain/entities/reader_preferences.dart';

class ReaderPalette {
  const ReaderPalette({
    required this.paper,
    required this.ink,
    required this.accent,
    required this.canvas,
    required this.highlight,
  });

  final Color paper;
  final Color ink;
  final Color accent;
  final Color canvas;
  final Color highlight;

  factory ReaderPalette.fromChoice(ReaderThemeChoice choice) {
    return switch (choice) {
      ReaderThemeChoice.light => const ReaderPalette(
        paper: Color(0xFFFAF6EE),
        ink: Color(0xFF1E1914),
        accent: Color(0xFF8A642E),
        canvas: Color(0xFFEDE7DB),
        highlight: Color(0xFFD9A441),
      ),
      ReaderThemeChoice.sepia => const ReaderPalette(
        paper: Color(0xFFF3E4C4),
        ink: Color(0xFF3B2A12),
        accent: Color(0xFF8B5E2A),
        canvas: Color(0xFFE3D2AE),
        highlight: Color(0xFFD79A32),
      ),
      ReaderThemeChoice.dark => const ReaderPalette(
        paper: Color(0xFF151310),
        ink: Color(0xFFECE3D5),
        accent: Color(0xFFC9A768),
        canvas: Color(0xFF090807),
        highlight: Color(0xFFE0B45B),
      ),
    };
  }
}

ThemeData buildAppTheme(ReaderThemeChoice choice) {
  final palette = ReaderPalette.fromChoice(choice);
  final brightness = choice == ReaderThemeChoice.dark
      ? Brightness.dark
      : Brightness.light;
  final onAccent = palette.accent.computeLuminance() > 0.45
      ? const Color(0xFF21170A)
      : Colors.white;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: palette.accent,
        brightness: brightness,
      ).copyWith(
        primary: palette.accent,
        onPrimary: onAccent,
        secondary: palette.accent,
        onSecondary: onAccent,
        surface: palette.paper,
        onSurface: palette.ink,
        onSurfaceVariant: palette.ink.withValues(alpha: 0.68),
        outline: palette.ink.withValues(alpha: 0.24),
        outlineVariant: palette.ink.withValues(alpha: 0.12),
      );

  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
  );

  return base.copyWith(
    scaffoldBackgroundColor: palette.canvas,
    appBarTheme: AppBarTheme(
      backgroundColor: palette.canvas,
      foregroundColor: palette.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: palette.ink,
        fontSize: 21,
        fontWeight: FontWeight.w700,
      ),
    ),
    iconTheme: IconThemeData(color: palette.ink.withValues(alpha: 0.86)),
    textTheme: base.textTheme.apply(
      bodyColor: palette.ink,
      displayColor: palette.ink,
    ),
    dividerColor: palette.ink.withValues(alpha: 0.12),
    cardTheme: CardThemeData(
      color: palette.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: palette.ink.withValues(alpha: 0.09)),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.paper,
      modalBackgroundColor: palette.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.paper,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: palette.ink,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: TextStyle(
        color: palette.ink.withValues(alpha: 0.82),
        fontSize: 15,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.paper,
      labelStyle: TextStyle(color: palette.ink.withValues(alpha: 0.68)),
      hintStyle: TextStyle(color: palette.ink.withValues(alpha: 0.45)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.ink.withValues(alpha: 0.18)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.ink.withValues(alpha: 0.18)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.accent, width: 1.5),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: palette.ink,
      contentTextStyle: TextStyle(color: palette.paper),
      behavior: SnackBarBehavior.floating,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.accent,
        foregroundColor: onAccent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: palette.accent),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.accent,
        side: BorderSide(color: palette.ink.withValues(alpha: 0.18)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
