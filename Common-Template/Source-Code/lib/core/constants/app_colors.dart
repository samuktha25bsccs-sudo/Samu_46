import 'package:flutter/material.dart';

/// Soft pastel Autiroutine brand palette:
/// Pastel Blue • Soft Lavender • Mint Green • Light Yellow
class AppColors {
  AppColors._();

  // Core Brand Pastels
  static const Color pastelBlue = Color(0xFF7CB7E8);
  static const Color pastelBlueDeep = Color(0xFF3E78AD);
  static const Color pastelBlueSoft = Color(0xFFEAF4FD);

  static const Color lavender = Color(0xFFB5A6E8);
  static const Color lavenderDeep = Color(0xFF6556A6);
  static const Color lavenderSoft = Color(0xFFF1EEFC);

  static const Color mint = Color(0xFF8ED4B5);
  static const Color mintDeep = Color(0xFF368262);
  static const Color mintSoft = Color(0xFFE7F7F0);

  static const Color butterYellow = Color(0xFFFBE394);
  static const Color butterYellowDeep = Color(0xFF9B7114);
  static const Color butterYellowSoft = Color(0xFFFFF8E1);

  // Friendly Neutral Light Surfaces
  static const Color lightBg = Color(0xFFF8FAFD);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF0F4FA);
  static const Color lightText = Color(0xFF243247);
  static const Color lightTextSecondary = Color(0xFF566780);
  static const Color lightBorder = Color(0xFFE0E7F2);

  // Calm Twilight Dark Surfaces
  static const Color darkBg = Color(0xFF141A24);
  static const Color darkSurface = Color(0xFF1D2533);
  static const Color darkSurfaceSubtle = Color(0xFF242F40);
  static const Color darkText = Color(0xFFF0F4FB);
  static const Color darkTextSecondary = Color(0xFFB3C0D4);
  static const Color darkBorder = Color(0xFF2F3C52);

  // Dark Soft Pastel Containers
  static const Color blueDarkSoft = Color(0xFF1C3044);
  static const Color lavenderDarkSoft = Color(0xFF282342);
  static const Color mintDarkSoft = Color(0xFF1B352B);
  static const Color yellowDarkSoft = Color(0xFF362F18);
  static const Color peachDarkSoft = Color(0xFF3A2422);

  // Semantic Aliases (kept compatible across screens & picture cards)
  static const Color teal = pastelBlueDeep;
  static const Color tealSoft = pastelBlueSoft;
  static const Color tealDarkSoft = blueDarkSoft;

  static const Color sky = pastelBlueDeep;
  static const Color skySoft = pastelBlueSoft;
  static const Color skyDarkSoft = blueDarkSoft;

  static const Color sage = mintDeep;
  static const Color sageSoft = mintSoft;
  static const Color sageDarkSoft = mintDarkSoft;

  static const Color honey = butterYellow;
  static const Color honeyDark = butterYellowDeep;
  static const Color honeySoft = butterYellowSoft;
  static const Color honeyDarkSoft = yellowDarkSoft;

  static const Color peach = Color(0xFFE29587);
  static const Color peachSoft = Color(0xFFFDEEEB);

  static const Color lavenderDarkSoftAlias = lavenderDarkSoft;

  /// Soft pastel brand gradient used subtly on headers, splash, and celebration cards.
  static LinearGradient brandGradient({bool isDark = false}) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? const [blueDarkSoft, lavenderDarkSoft, mintDarkSoft]
          : const [pastelBlueSoft, lavenderSoft, mintSoft],
    );
  }

  /// Soft yellow-to-lavender accent gradient for Star Jar & celebrations.
  static LinearGradient rewardGradient({bool isDark = false}) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? const [yellowDarkSoft, lavenderDarkSoft]
          : const [butterYellowSoft, lavenderSoft],
    );
  }

  static ColorPair cardColorPair(String key, {bool isDark = false}) {
    switch (key) {
      case 'sky':
        return ColorPair(
          background: isDark ? blueDarkSoft : pastelBlueSoft,
          foreground: isDark ? const Color(0xFF9AC9F2) : pastelBlueDeep,
          swatch: pastelBlue,
          label: 'Pastel Blue',
        );
      case 'sage':
        return ColorPair(
          background: isDark ? mintDarkSoft : mintSoft,
          foreground: isDark ? const Color(0xFF9AE0C1) : mintDeep,
          swatch: mint,
          label: 'Mint Green',
        );
      case 'honey':
        return ColorPair(
          background: isDark ? yellowDarkSoft : butterYellowSoft,
          foreground: isDark ? const Color(0xFFFFEAA6) : butterYellowDeep,
          swatch: butterYellow,
          label: 'Light Yellow',
        );
      case 'peach':
        return ColorPair(
          background: isDark ? peachDarkSoft : peachSoft,
          foreground: isDark ? const Color(0xFFF2ABA0) : const Color(0xFFB56052),
          swatch: peach,
          label: 'Soft Blush',
        );
      case 'lavender':
        return ColorPair(
          background: isDark ? lavenderDarkSoft : lavenderSoft,
          foreground: isDark ? const Color(0xFFC8BBF5) : lavenderDeep,
          swatch: lavender,
          label: 'Soft Lavender',
        );
      case 'teal':
      default:
        return ColorPair(
          background: isDark ? blueDarkSoft : pastelBlueSoft,
          foreground: isDark ? const Color(0xFF9AC9F2) : pastelBlueDeep,
          swatch: pastelBlue,
          label: 'Sky Blue',
        );
    }
  }

  static const List<String> colorKeys = [
    'sky',
    'lavender',
    'sage',
    'honey',
    'peach',
    'teal',
  ];
}

class ColorPair {
  const ColorPair({
    required this.background,
    required this.foreground,
    required this.swatch,
    required this.label,
  });

  final Color background;
  final Color foreground;
  final Color swatch;
  final String label;
}
