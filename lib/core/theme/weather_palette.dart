import 'package:flutter/material.dart';

import '../../data/models/weather_condition.dart';

class WeatherPalette {
  const WeatherPalette({
    required this.gradientColors,
    required this.glowPrimary,
    required this.glowSecondary,
    required this.accent,
  });

  final List<Color> gradientColors;
  final Color glowPrimary;
  final Color glowSecondary;
  final Color accent;

  static WeatherPalette resolve({
    WeatherCondition? condition,
    required Brightness brightness,
  }) {
    final isDark = brightness == Brightness.dark;
    if (condition == null) {
      return isDark
          ? const WeatherPalette(
              gradientColors: [
                Color(0xFF070F1F),
                Color(0xFF0E1B36),
                Color(0xFF15284B),
              ],
              glowPrimary: Color(0xFF38BDF8),
              glowSecondary: Color(0xFF6366F1),
              accent: Color(0xFF38BDF8),
            )
          : const WeatherPalette(
              gradientColors: [
                Color(0xFFD9EEFF),
                Color(0xFFEAF5FF),
                Color(0xFFF6FAFF),
              ],
              glowPrimary: Color(0xFF38BDF8),
              glowSecondary: Color(0xFFFBBF24),
              accent: Color(0xFF0284C7),
            );
    }

    final isNight = condition.isNight;

    return switch (condition.type) {
      WeatherConditionType.clear when isNight => isDark
          ? const WeatherPalette(
              gradientColors: [
                Color(0xFF050A18),
                Color(0xFF0E1835),
                Color(0xFF1B244A),
              ],
              glowPrimary: Color(0xFF818CF8),
              glowSecondary: Color(0xFF38BDF8),
              accent: Color(0xFFA5B4FC),
            )
          : const WeatherPalette(
              gradientColors: [
                Color(0xFFC7D2FE),
                Color(0xFFE0E7FF),
                Color(0xFFEEF2FF),
              ],
              glowPrimary: Color(0xFF6366F1),
              glowSecondary: Color(0xFF38BDF8),
              accent: Color(0xFF4F46E5),
            ),
      WeatherConditionType.clear => isDark
          ? const WeatherPalette(
              gradientColors: [
                Color(0xFF08203E),
                Color(0xFF0E3966),
                Color(0xFF17558B),
              ],
              glowPrimary: Color(0xFFFBBF24),
              glowSecondary: Color(0xFF38BDF8),
              accent: Color(0xFFFCD34D),
            )
          : const WeatherPalette(
              gradientColors: [
                Color(0xFFBAE6FD),
                Color(0xFFE0F2FE),
                Color(0xFFFFFBEB),
              ],
              glowPrimary: Color(0xFFF59E0B),
              glowSecondary: Color(0xFF0EA5E9),
              accent: Color(0xFF0284C7),
            ),
      WeatherConditionType.partlyCloudy => isDark
          ? const WeatherPalette(
              gradientColors: [
                Color(0xFF0B192E),
                Color(0xFF1A3152),
                Color(0xFF28466E),
              ],
              glowPrimary: Color(0xFF38BDF8),
              glowSecondary: Color(0xFFF59E0B),
              accent: Color(0xFF7DD3FC),
            )
          : const WeatherPalette(
              gradientColors: [
                Color(0xFFCBDFF4),
                Color(0xFFE3EEF9),
                Color(0xFFF4F8FC),
              ],
              glowPrimary: Color(0xFF0EA5E9),
              glowSecondary: Color(0xFFFBBF24),
              accent: Color(0xFF0369A1),
            ),
      WeatherConditionType.cloudy => isDark
          ? const WeatherPalette(
              gradientColors: [
                Color(0xFF0F172A),
                Color(0xFF1E293B),
                Color(0xFF334155),
              ],
              glowPrimary: Color(0xFF94A3B8),
              glowSecondary: Color(0xFF475569),
              accent: Color(0xFF94A3B8),
            )
          : const WeatherPalette(
              gradientColors: [
                Color(0xFFCBD5E1),
                Color(0xFFE2E8F0),
                Color(0xFFF1F5F9),
              ],
              glowPrimary: Color(0xFF64748B),
              glowSecondary: Color(0xFF94A3B8),
              accent: Color(0xFF475569),
            ),
      WeatherConditionType.rain || WeatherConditionType.drizzle => isDark
          ? const WeatherPalette(
              gradientColors: [
                Color(0xFF071526),
                Color(0xFF102A43),
                Color(0xFF1B3B5A),
              ],
              glowPrimary: Color(0xFF0EA5E9),
              glowSecondary: Color(0xFF2DD4BF),
              accent: Color(0xFF38BDF8),
            )
          : const WeatherPalette(
              gradientColors: [
                Color(0xFFBFDBFE),
                Color(0xFFDBEAFE),
                Color(0xFFECFDF5),
              ],
              glowPrimary: Color(0xFF0284C7),
              glowSecondary: Color(0xFF14B8A6),
              accent: Color(0xFF0369A1),
            ),
      WeatherConditionType.thunderstorm => isDark
          ? const WeatherPalette(
              gradientColors: [
                Color(0xFF0B0A1E),
                Color(0xFF1B193D),
                Color(0xFF2B275C),
              ],
              glowPrimary: Color(0xFFA855F7),
              glowSecondary: Color(0xFFFACC15),
              accent: Color(0xFFC084FC),
            )
          : const WeatherPalette(
              gradientColors: [
                Color(0xFFD8B4FE),
                Color(0xFFE2E8F0),
                Color(0xFFF3E8FF),
              ],
              glowPrimary: Color(0xFF7E22CE),
              glowSecondary: Color(0xFFEAB308),
              accent: Color(0xFF6D28D9),
            ),
      WeatherConditionType.snow => isDark
          ? const WeatherPalette(
              gradientColors: [
                Color(0xFF0F2033),
                Color(0xFF1E3A56),
                Color(0xFF2D5173),
              ],
              glowPrimary: Color(0xFFBAE6FD),
              glowSecondary: Color(0xFFE0F2FE),
              accent: Color(0xFFBAE6FD),
            )
          : const WeatherPalette(
              gradientColors: [
                Color(0xFFE0F2FE),
                Color(0xFFF0F9FF),
                Color(0xFFFFFFFF),
              ],
              glowPrimary: Color(0xFF7DD3FC),
              glowSecondary: Color(0xFFBAE6FD),
              accent: Color(0xFF0284C7),
            ),
      WeatherConditionType.mist => isDark
          ? const WeatherPalette(
              gradientColors: [
                Color(0xFF131B26),
                Color(0xFF222E3C),
                Color(0xFF324152),
              ],
              glowPrimary: Color(0xFF94A3B8),
              glowSecondary: Color(0xFF64748B),
              accent: Color(0xFFCBD5E1),
            )
          : const WeatherPalette(
              gradientColors: [
                Color(0xFFD7DEE6),
                Color(0xFFE8EDF2),
                Color(0xFFF8FAFC),
              ],
              glowPrimary: Color(0xFF94A3B8),
              glowSecondary: Color(0xFFCBD5E1),
              accent: Color(0xFF475569),
            ),
    };
  }
}
