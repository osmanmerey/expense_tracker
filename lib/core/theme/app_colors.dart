import 'package:flutter/material.dart';

/// Semantic brand palette for light and dark themes.
abstract final class AppColors {
  // Dark surfaces
  static const Color darkBackground = Color(0xFF1A1C29);
  static const Color darkSurface = Color(0xFF252733);
  static const Color darkSurfaceHigh = Color(0xFF2C2F3E);
  static const Color darkTextPrimary = Color(0xFFF4F6F8);
  static const Color darkTextSecondary = Color(0xFFB8BEC8);
  static const Color darkBorder = Color(0xFF3A3E4F);

  // Light — soft teal-tinted, not flat white
  static const Color lightBackground = Color(0xFFF1FAF9);
  static const Color lightSurface = Color(0xFFF8FDFC);
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  static const Color lightSurfaceAccent = Color(0xFFE5F6F3);
  static const Color lightTextPrimary = Color(0xFF163330);
  static const Color lightTextSecondary = Color(0xFF536E6A);
  static const Color lightBorder = Color(0xFFCCE7E3);

  /// Alias kept for call sites that used the old name.
  static const Color lightSurfaceHigh = lightSurfaceAccent;

  static const Color primary = Color(0xFF159A92);
  static const Color accent = Color(0xFF2DD4BF);
  static const Color accentDeep = Color(0xFF159A92);

  /// Distinct hue families for charts (light theme — saturated enough on soft teal).
  static const List<Color> chartPaletteLight = [
    Color(0xFF2563EB), // blue
    Color(0xFFEA580C), // orange
    Color(0xFF7C3AED), // purple
    Color(0xFFDB2777), // pink
    Color(0xFFCA8A04), // yellow/gold
    Color(0xFF16A34A), // green
    Color(0xFFDC2626), // red
    Color(0xFF0891B2), // cyan
  ];

  /// Slightly brighter variants for dark theme surfaces.
  static const List<Color> chartPaletteDark = [
    Color(0xFF60A5FA), // blue
    Color(0xFFFB923C), // orange
    Color(0xFFA78BFA), // purple
    Color(0xFFF472B6), // pink
    Color(0xFFFBBF24), // yellow
    Color(0xFF4ADE80), // green
    Color(0xFFF87171), // red
    Color(0xFF22D3EE), // cyan
  ];

  /// Stable index for known product categories (order-independent of data load).
  static const Map<String, int> _knownCategoryIndex = {
    'Yemek': 5,
    'Ulaşım': 0,
    'Fatura': 1,
    'Market': 2,
    'Diğer': 7,
  };

  /// Deterministic category → color. Same name always maps to the same slot.
  static Color categoryColor(
    String category, {
    Brightness brightness = Brightness.light,
  }) {
    final palette = brightness == Brightness.dark
        ? chartPaletteDark
        : chartPaletteLight;
    final index = _knownCategoryIndex[category] ??
        (_stableHash(category) % palette.length);
    return palette[index];
  }

  /// FNV-1a inspired stable hash (consistent across platforms / restarts).
  static int _stableHash(String input) {
    var hash = 0x811C9DC5;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }
}
