import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Modern type roles — body uses Outfit; amounts use Space Grotesk for contrast.
class AppTypography {
  AppTypography._();

  /// High-contrast amount style; pass [color] from theme when possible.
  static TextStyle price({
    double fontSize = 18,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    Brightness brightness = Brightness.light,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ??
          (brightness == Brightness.dark
              ? const Color(0xFFF4F6F8)
              : const Color(0xFF163330)),
      letterSpacing: letterSpacing ?? -0.4,
      height: height ?? 1.1,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle priceOnDark({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w700,
  }) {
    return price(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: const Color(0xFFF0FDFA),
      letterSpacing: -0.6,
    );
  }

  static TextStyle brand({
    double fontSize = 28,
    Color? color,
    Brightness brightness = Brightness.light,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      color: color ??
          (brightness == Brightness.dark
              ? const Color(0xFFF4F6F8)
              : const Color(0xFF163330)),
      letterSpacing: -0.8,
      height: 1.15,
    );
  }

  static TextTheme bodyTextTheme(ColorScheme colors) {
    final base = GoogleFonts.outfitTextTheme();
    return base.copyWith(
      headlineMedium: GoogleFonts.spaceGrotesk(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: colors.onSurface,
      ),
      titleLarge: GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
      titleMedium: GoogleFonts.outfit(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
      bodyLarge: GoogleFonts.outfit(
        fontSize: 16,
        height: 1.35,
        color: colors.onSurface,
      ),
      bodyMedium: GoogleFonts.outfit(
        fontSize: 14,
        height: 1.35,
        color: colors.onSurfaceVariant,
      ),
      labelLarge: GoogleFonts.outfit(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
    );
  }
}
