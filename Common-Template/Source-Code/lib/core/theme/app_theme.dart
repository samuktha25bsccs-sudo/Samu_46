import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Material 3 pastel themes built around Autiroutine's four signature colors:
/// Pastel Blue • Soft Lavender • Mint Green • Light Yellow.
class AppTheme {
  AppTheme._();

  static ThemeData light({bool highContrast = false}) {
    const baseColorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.pastelBlueDeep,
      onPrimary: Colors.white,
      primaryContainer: AppColors.pastelBlueSoft,
      onPrimaryContainer: AppColors.lightText,
      secondary: AppColors.mintDeep,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.mintSoft,
      onSecondaryContainer: AppColors.lightText,
      tertiary: AppColors.lavenderDeep,
      onTertiary: Colors.white,
      tertiaryContainer: AppColors.lavenderSoft,
      onTertiaryContainer: AppColors.lightText,
      error: Color(0xFFC46B5C),
      onError: Colors.white,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightText,
      onSurfaceVariant: AppColors.lightTextSecondary,
      outline: AppColors.lightBorder,
      surfaceContainerHighest: AppColors.lightSurfaceSubtle,
    );
    final colorScheme = highContrast
        ? baseColorScheme.copyWith(
            primary: const Color(0xFF003B5C),
            onPrimary: Colors.white,
            primaryContainer: const Color(0xFFD4EAF8),
            onPrimaryContainer: const Color(0xFF001725),
            secondary: const Color(0xFF00552F),
            onSecondary: Colors.white,
            secondaryContainer: const Color(0xFFD0F1DD),
            onSecondaryContainer: const Color(0xFF00210F),
            tertiary: const Color(0xFF4A327D),
            onTertiary: Colors.white,
            tertiaryContainer: const Color(0xFFE9DFFF),
            onTertiaryContainer: const Color(0xFF1E103C),
            error: const Color(0xFF9D2118),
            onError: Colors.white,
            surface: Colors.white,
            onSurface: const Color(0xFF111111),
            onSurfaceVariant: const Color(0xFF303030),
            outline: const Color(0xFF505050),
            outlineVariant: const Color(0xFF737373),
            surfaceContainerHighest: const Color(0xFFF0F0F0),
          )
        : baseColorScheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
          highContrast ? Colors.white : AppColors.lightBg,
      appBarTheme: AppBarTheme(
        backgroundColor: highContrast ? Colors.white : AppColors.lightBg,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: highContrast
            ? colorScheme.primaryContainer
            : AppColors.lavenderSoft,
        height: 76,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: highContrast ? Colors.white : AppColors.lightSurfaceSubtle,
        selectedColor: highContrast
            ? colorScheme.primaryContainer
            : AppColors.pastelBlueSoft,
        side: BorderSide(color: colorScheme.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return highContrast
                  ? colorScheme.primaryContainer
                  : AppColors.lavenderSoft;
            }
            return highContrast ? Colors.white : AppColors.lightSurfaceSubtle;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return highContrast
                  ? colorScheme.onPrimaryContainer
                  : AppColors.lavenderDeep;
            }
            return colorScheme.onSurfaceVariant;
          }),
          side: WidgetStatePropertyAll(
            BorderSide(color: colorScheme.outline, width: 1.4),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: highContrast ? Colors.white : AppColors.lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outline, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outline, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(56, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(56, 56),
          side: BorderSide(color: colorScheme.outline, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  static ThemeData dark({bool highContrast = false}) {
    const baseColorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF8FC5F2),
      onPrimary: Color(0xFF102030),
      primaryContainer: AppColors.blueDarkSoft,
      onPrimaryContainer: AppColors.darkText,
      secondary: Color(0xFF96DBBC),
      onSecondary: Color(0xFF10261D),
      secondaryContainer: AppColors.mintDarkSoft,
      onSecondaryContainer: AppColors.darkText,
      tertiary: Color(0xFFC2B5F0),
      onTertiary: Color(0xFF1C1732),
      tertiaryContainer: AppColors.lavenderDarkSoft,
      onTertiaryContainer: AppColors.darkText,
      error: Color(0xFFF2ABA0),
      onError: Color(0xFF281614),
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkText,
      onSurfaceVariant: AppColors.darkTextSecondary,
      outline: AppColors.darkBorder,
      surfaceContainerHighest: AppColors.darkSurfaceSubtle,
    );
    final colorScheme = highContrast
        ? baseColorScheme.copyWith(
            primary: const Color(0xFFB7DFFF),
            onPrimary: const Color(0xFF001D32),
            primaryContainer: const Color(0xFF164363),
            onPrimaryContainer: const Color(0xFFE5F4FF),
            secondary: const Color(0xFFB5F1CF),
            onSecondary: const Color(0xFF002112),
            secondaryContainer: const Color(0xFF12472F),
            onSecondaryContainer: const Color(0xFFD5F8E2),
            tertiary: const Color(0xFFD4C5FF),
            onTertiary: const Color(0xFF26104A),
            tertiaryContainer: const Color(0xFF463570),
            onTertiaryContainer: const Color(0xFFF1EAFF),
            error: const Color(0xFFFFB4AB),
            onError: const Color(0xFF690005),
            surface: const Color(0xFF101010),
            onSurface: Colors.white,
            onSurfaceVariant: const Color(0xFFE0E0E0),
            outline: const Color(0xFFC0C0C0),
            outlineVariant: const Color(0xFF9E9E9E),
            surfaceContainerHighest: const Color(0xFF303030),
          )
        : baseColorScheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
          highContrast ? const Color(0xFF000000) : AppColors.darkBg,
      appBarTheme: AppBarTheme(
        backgroundColor:
            highContrast ? const Color(0xFF000000) : AppColors.darkBg,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: highContrast
            ? colorScheme.primaryContainer
            : AppColors.lavenderDarkSoft,
        height: 76,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return highContrast
                  ? colorScheme.primaryContainer
                  : AppColors.lavenderDarkSoft;
            }
            return highContrast
                ? const Color(0xFF101010)
                : AppColors.darkSurfaceSubtle;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return highContrast
                  ? colorScheme.onPrimaryContainer
                  : const Color(0xFFC2B5F0);
            }
            return colorScheme.onSurfaceVariant;
          }),
          side: WidgetStatePropertyAll(
            BorderSide(color: colorScheme.outline, width: 1.4),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: highContrast
            ? const Color(0xFF101010)
            : AppColors.darkSurfaceSubtle,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outline, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outline, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(56, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(56, 56),
          side: BorderSide(color: colorScheme.outline, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
