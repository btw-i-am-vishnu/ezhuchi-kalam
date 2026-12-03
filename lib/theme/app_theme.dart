import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const ink = Color(0xFF090909);
  static const paper = Color(0xFFFFFFFF);
  static const canvas = Color(0xFFF0F1F3);
  static const muted = Color(0xFF66686B);
  static const line = Color(0xFFE2E3E5);
  static const teal = Color(0xFF050505);
  static const violet = Color(0xFF65676A);
  static const mint = Color(0xFFE8E9EB);
  static const lavender = Color(0xFFF4F4F5);
  static const signalRed = Color(0xFF111111);

  static ThemeData get light {
    final base = ThemeData.light();
    final colors = ColorScheme.fromSeed(
      seedColor: teal,
      brightness: Brightness.light,
    ).copyWith(
      primary: teal,
      onPrimary: paper,
      secondary: violet,
      onSecondary: paper,
      surface: paper,
      onSurface: ink,
      error: signalRed,
      onError: paper,
    );

    return base.copyWith(
      colorScheme: colors,
      scaffoldBackgroundColor: canvas,
      textTheme:
          base.textTheme.apply(bodyColor: ink, displayColor: ink).copyWith(
                headlineMedium: base.textTheme.headlineMedium?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.6,
                ),
                headlineSmall: base.textTheme.headlineSmall?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.7,
                ),
                titleLarge: base.textTheme.titleLarge?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.3,
                ),
                titleMedium: base.textTheme.titleMedium?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w700,
                ),
                labelMedium: base.textTheme.labelMedium?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
      appBarTheme: const AppBarTheme(
        backgroundColor: paper,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: ink,
          fontWeight: FontWeight.w800,
          fontSize: 16,
          letterSpacing: .2,
        ),
      ),
      cardTheme: CardThemeData(
        color: paper,
        elevation: 1,
        shadowColor: const Color(0x1A29345C),
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: paper,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: const TextStyle(color: ink),
        hintStyle: const TextStyle(color: muted),
        floatingLabelStyle: const TextStyle(color: teal),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: teal, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: paper,
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size(44, 48),
          side: const BorderSide(color: line),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: teal),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: paper,
        selectedColor: const Color(0xFFE5E6E8),
        checkmarkColor: ink,
        side: const BorderSide(color: line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        labelStyle: const TextStyle(
          color: ink,
          fontWeight: FontWeight.w600,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: paper,
        indicatorColor: const Color(0xFFE5E6E8),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              color: states.contains(WidgetState.selected) ? teal : muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            )),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              color: teal,
            )),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: paper,
        surfaceTintColor: paper,
        showDragHandle: true,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: const TextStyle(color: paper),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dividerTheme: const DividerThemeData(color: line, thickness: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: teal),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: teal,
        foregroundColor: paper,
        shape: CircleBorder(),
      ),
    );
  }
}
