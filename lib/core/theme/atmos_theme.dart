import 'package:flutter/material.dart';

@immutable
class AtmosColors extends ThemeExtension<AtmosColors> {
  const AtmosColors({
    required this.cardSurface,
    required this.cardSurfaceElevated,
    required this.cardBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.pillBackground,
    required this.accent,
    required this.warmBarStart,
    required this.warmBarEnd,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  final Color cardSurface;
  final Color cardSurfaceElevated;
  final Color cardBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color pillBackground;
  final Color accent;
  final Color warmBarStart;
  final Color warmBarEnd;
  final Color shimmerBase;
  final Color shimmerHighlight;

  @override
  AtmosColors copyWith({
    Color? cardSurface,
    Color? cardSurfaceElevated,
    Color? cardBorder,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? pillBackground,
    Color? accent,
    Color? warmBarStart,
    Color? warmBarEnd,
    Color? shimmerBase,
    Color? shimmerHighlight,
  }) {
    return AtmosColors(
      cardSurface: cardSurface ?? this.cardSurface,
      cardSurfaceElevated: cardSurfaceElevated ?? this.cardSurfaceElevated,
      cardBorder: cardBorder ?? this.cardBorder,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      pillBackground: pillBackground ?? this.pillBackground,
      accent: accent ?? this.accent,
      warmBarStart: warmBarStart ?? this.warmBarStart,
      warmBarEnd: warmBarEnd ?? this.warmBarEnd,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
    );
  }

  @override
  AtmosColors lerp(ThemeExtension<AtmosColors>? other, double t) {
    if (other is! AtmosColors) return this;
    return AtmosColors(
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      cardSurfaceElevated:
          Color.lerp(cardSurfaceElevated, other.cardSurfaceElevated, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      pillBackground: Color.lerp(pillBackground, other.pillBackground, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      warmBarStart: Color.lerp(warmBarStart, other.warmBarStart, t)!,
      warmBarEnd: Color.lerp(warmBarEnd, other.warmBarEnd, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight:
          Color.lerp(shimmerHighlight, other.shimmerHighlight, t)!,
    );
  }

  static const light = AtmosColors(
    cardSurface: Color(0xCCFFFFFF),
    cardSurfaceElevated: Color(0xEAFFFFFF),
    cardBorder: Color(0x88FFFFFF),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF334155),
    textMuted: Color(0xFF64748B),
    pillBackground: Color(0x99F1F5F9),
    accent: Color(0xFF0284C7),
    warmBarStart: Color(0xFF38BDF8),
    warmBarEnd: Color(0xFFF59E0B),
    shimmerBase: Color(0x66CBD5E1),
    shimmerHighlight: Color(0xAAFFFFFF),
  );

  static const dark = AtmosColors(
    cardSurface: Color(0x990F172A),
    cardSurfaceElevated: Color(0xCC1E293B),
    cardBorder: Color(0x26FFFFFF),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    pillBackground: Color(0x22FFFFFF),
    accent: Color(0xFF38BDF8),
    warmBarStart: Color(0xFF38BDF8),
    warmBarEnd: Color(0xFFFB923C),
    shimmerBase: Color(0x551E293B),
    shimmerHighlight: Color(0x77334155),
  );
}

class AtmosTheme {
  const AtmosTheme._();

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: Color(0xFF0284C7),
      onPrimary: Colors.white,
      secondary: Color(0xFF0EA5E9),
      onSecondary: Colors.white,
      surface: Color(0xFFF8FAFC),
      onSurface: Color(0xFF0F172A),
      error: Color(0xFFDC2626),
      onError: Colors.white,
    );

    return _baseTheme(
      brightness: Brightness.light,
      colorScheme: scheme,
      atmosColors: AtmosColors.light,
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: Color(0xFF38BDF8),
      onPrimary: Color(0xFF082F49),
      secondary: Color(0xFF7DD3FC),
      onSecondary: Color(0xFF082F49),
      surface: Color(0xFF0B1120),
      onSurface: Color(0xFFF8FAFC),
      error: Color(0xFFF87171),
      onError: Color(0xFF450A0A),
    );

    return _baseTheme(
      brightness: Brightness.dark,
      colorScheme: scheme,
      atmosColors: AtmosColors.dark,
    );
  }

  static ThemeData _baseTheme({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required AtmosColors atmosColors,
  }) {
    final textTheme = TextTheme(
      displayLarge: TextStyle(
        fontSize: 72,
        fontWeight: FontWeight.w300,
        letterSpacing: -2.5,
        height: 1.0,
        color: atmosColors.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: atmosColors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: atmosColors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: atmosColors.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: atmosColors.textSecondary,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: atmosColors.textSecondary,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: atmosColors.textMuted,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: textTheme,
      extensions: [atmosColors],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: atmosColors.textPrimary,
        titleTextStyle: textTheme.titleLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: atmosColors.cardSurfaceElevated,
        hintStyle: TextStyle(color: atmosColors.textMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: atmosColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: atmosColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: atmosColors.accent, width: 1.5),
        ),
      ),
    );
  }
}

extension AtmosColorsContext on BuildContext {
  AtmosColors get atmosColors =>
      Theme.of(this).extension<AtmosColors>() ?? AtmosColors.light;
}
