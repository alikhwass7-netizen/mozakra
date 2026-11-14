import 'package:flutter/material.dart';

/// Spacing tokens strictly snapped to a 4px grid (`unslop-flutter`).
abstract final class AppSpace {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20;
  static const double x6 = 24;
  static const double x8 = 32;
  static const double x10 = 40;
  static const double x12 = 48;
}

/// Corner radii following nested geometry rules (`inner = max(4, outer - padding)`).
abstract final class AppRadius {
  static const double chip = 6;
  static const double control = 10;
  static const double card = 16;
  static const double sheet = 20;
}

/// Unified calm motion curve and durations.
abstract final class AppMotion {
  static const Curve curve = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 360);
}

/// Warm paper-and-ink surface, text, and semantic tokens.
@immutable
class AppSurfaceTokens extends ThemeExtension<AppSurfaceTokens> {
  const AppSurfaceTokens({
    required this.sidebar,
    required this.background,
    required this.surface,
    required this.raised,
    required this.hairline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.positive,
    required this.negative,
    required this.warning,
  });

  final Color sidebar;
  final Color background;
  final Color surface;
  final Color raised;
  final Color hairline;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color positive;
  final Color negative;
  final Color warning;

  static const AppSurfaceTokens light = AppSurfaceTokens(
    sidebar: Color(0xFFF0EBE1),
    background: Color(0xFFF7F4EE),
    surface: Color(0xFFFDFBF7),
    raised: Color(0xFFEFE9DF),
    hairline: Color(0x141F1B16), // #1F1B16 at ~8%
    textPrimary: Color(0xFF1F1B16),
    textSecondary: Color(0xFF5E554A),
    textMuted: Color(0xFF7B7266),
    accent: Color(0xFF9E4F0E), // 5.87:1 contrast with white
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0x179E4F0E),
    positive: Color(0xFF16A34A),
    negative: Color(0xFFDC2626),
    warning: Color(0xFFC97A16),
  );

  static const AppSurfaceTokens dark = AppSurfaceTokens(
    sidebar: Color(0xFF12110F),
    background: Color(0xFF161513),
    surface: Color(0xFF1C1A18),
    raised: Color(0xFF262421),
    hairline: Color(0x17EFE9DE), // #EFE9DE at ~9%
    textPrimary: Color(0xFFEFE9DE),
    textSecondary: Color(0xFFAAA398),
    textMuted: Color(0xFF8A847A),
    accent: Color(0xFFE0923E), // 7.18:1 contrast with #161513
    onAccent: Color(0xFF161513),
    accentSoft: Color(0x1FE0923E),
    positive: Color(0xFF4CC38A),
    negative: Color(0xFFE5484D),
    warning: Color(0xFFE5A93C),
  );

  static AppSurfaceTokens of(BuildContext context) {
    return Theme.of(context).extension<AppSurfaceTokens>() ?? light;
  }

  @override
  AppSurfaceTokens copyWith({
    Color? sidebar,
    Color? background,
    Color? surface,
    Color? raised,
    Color? hairline,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? onAccent,
    Color? accentSoft,
    Color? positive,
    Color? negative,
    Color? warning,
  }) {
    return AppSurfaceTokens(
      sidebar: sidebar ?? this.sidebar,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      raised: raised ?? this.raised,
      hairline: hairline ?? this.hairline,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentSoft: accentSoft ?? this.accentSoft,
      positive: positive ?? this.positive,
      negative: negative ?? this.negative,
      warning: warning ?? this.warning,
    );
  }

  @override
  AppSurfaceTokens lerp(AppSurfaceTokens? other, double t) {
    if (other is! AppSurfaceTokens) return this;
    return AppSurfaceTokens(
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      raised: Color.lerp(raised, other.raised, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

/// Restrained earth-toned subject swatches compatible with Warm paper & ink.
abstract final class SubjectPalette {
  static const List<int> colorValues = [
    0xFF9E4F0E, // Burnished Amber
    0xFF2B5B78, // Ink Cobalt
    0xFF2F6F4E, // Sage Leaf
    0xFF8C3B3B, // Terracotta Clay
    0xFF5D536B, // Muted Plum Slate
  ];

  static Color resolve(int hexValue, Brightness brightness) {
    final base = Color(hexValue);
    if (brightness == Brightness.light) return base;
    // Gently lift luminance on dark backgrounds while keeping restraint.
    final hsl = HSLColor.fromColor(base);
    return hsl
        .withLightness((hsl.lightness + 0.22).clamp(0.45, 0.72))
        .withSaturation((hsl.saturation * 0.9).clamp(0.25, 0.65))
        .toColor();
  }
}

