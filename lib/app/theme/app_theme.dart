import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_tokens.dart';

/// Builds Light and Dark [ThemeData] using the Warm neutral ramp and IBM Plex typography.
abstract final class AppTheme {
  static const String uiFont = 'IBMPlexSansArabic';
  static const String monoFont = 'IBMPlexMono';

  static TextStyle mono(
    BuildContext context, {
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double height = 1.2,
  }) {
    final tokens = AppSurfaceTokens.of(context);
    return TextStyle(
      fontFamily: monoFont,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      color: color ?? tokens.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData light() => _build(Brightness.light, AppSurfaceTokens.light);

  static ThemeData dark() => _build(Brightness.dark, AppSurfaceTokens.dark);

  static ThemeData _build(Brightness brightness, AppSurfaceTokens tokens) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      secondary: tokens.raised,
      onSecondary: tokens.textPrimary,
      error: tokens.negative,
      onError: Colors.white,
      surface: tokens.surface,
      onSurface: tokens.textPrimary,
      outline: tokens.hairline,
      surfaceContainerHighest: tokens.raised,
      onSurfaceVariant: tokens.textSecondary,
    );

    final textTheme = TextTheme(
      displaySmall: TextStyle(
        fontFamily: uiFont,
        fontSize: 32,
        height: 1.2,
        fontWeight: FontWeight.w500,
        color: tokens.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      headlineSmall: TextStyle(
        fontFamily: uiFont,
        fontSize: 24,
        height: 1.25,
        fontWeight: FontWeight.w500,
        color: tokens.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: uiFont,
        fontSize: 19,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: tokens.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: uiFont,
        fontSize: 16,
        height: 1.4,
        fontWeight: FontWeight.w500,
        color: tokens.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontFamily: uiFont,
        fontSize: 15,
        height: 1.55,
        fontWeight: FontWeight.w400,
        color: tokens.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: uiFont,
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: tokens.textSecondary,
      ),
      bodySmall: TextStyle(
        fontFamily: uiFont,
        fontSize: 12.5,
        height: 1.4,
        fontWeight: FontWeight.w400,
        color: tokens.textMuted,
      ),
      labelLarge: TextStyle(
        fontFamily: uiFont,
        fontSize: 14,
        height: 1.2,
        fontWeight: FontWeight.w500,
        color: tokens.textPrimary,
      ),
      labelSmall: TextStyle(
        fontFamily: uiFont,
        fontSize: 12,
        height: 1.2,
        fontWeight: FontWeight.w500,
        color: tokens.textMuted,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: uiFont,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.background,
      textTheme: textTheme,
      extensions: [tokens],
      dividerTheme: DividerThemeData(
        color: tokens.hairline,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.background,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: tokens.hairline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.raised,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpace.x4,
          vertical: AppSpace.x3,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide(color: tokens.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide(color: tokens.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide(color: tokens.accent, width: 1.5),
        ),
        hintStyle: TextStyle(
          fontFamily: uiFont,
          fontSize: 14,
          color: tokens.textMuted,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.accent,
          foregroundColor: tokens.onAccent,
          minimumSize: const Size(0, AppSpace.x12),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.x5,
            vertical: AppSpace.x3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          textStyle: const TextStyle(
            fontFamily: uiFont,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.textPrimary,
          backgroundColor: tokens.surface,
          minimumSize: const Size(0, AppSpace.x12),
          side: BorderSide(color: tokens.hairline),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.x4,
            vertical: AppSpace.x3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          textStyle: const TextStyle(
            fontFamily: uiFont,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.accent,
          minimumSize: const Size(48, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          textStyle: const TextStyle(
            fontFamily: uiFont,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surface,
        elevation: 0,
        height: 68,
        indicatorColor: tokens.accentSoft,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: uiFont,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? tokens.accent : tokens.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 21,
            color: selected ? tokens.accent : tokens.textMuted,
          );
        }),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.surface,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          side: BorderSide(color: tokens.hairline),
        ),
      ),
    );
  }
}

