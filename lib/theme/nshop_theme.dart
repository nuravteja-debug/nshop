import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Formats a numeric amount in Indian Rupee (`₹`) format with Indian grouping.
String formatInr(num amount, {bool showDecimals = false}) {
  final negative = amount < 0;
  final absVal = amount.abs();
  final fixed = showDecimals
      ? absVal.toStringAsFixed(2)
      : absVal.round().toString();
  final parts = fixed.split('.');
  final intPart = parts[0];
  final decPart = parts.length > 1 ? '.${parts[1]}' : '';

  String formatted;
  if (intPart.length <= 3) {
    formatted = intPart;
  } else {
    final last3 = intPart.substring(intPart.length - 3);
    var rest = intPart.substring(0, intPart.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    formatted = '${groups.join(',')},$last3';
  }
  return '${negative ? '-' : ''}₹$formatted$decPart';
}

/// Color tokens from NShop Editorial Commerce DESIGN.md.
abstract final class NShopColors {
  static const Color accent = Color(0xFFD95D39);
  static const Color success = Color(0xFF114232);
  static const Color warning = Color(0xFFB45309);

  // Light palette
  static const Color primary = Color(0xFF002B1E);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF114232);
  static const Color onPrimaryContainer = Color(0xFFBBEDD6);

  static const Color secondary = Color(0xFFA73918);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFFDBD1);
  static const Color onSecondaryContainer = Color(0xFF601500);

  static const Color tertiary = Color(0xFF401816);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF5A2D2A);
  static const Color onTertiaryContainer = Color(0xFFFFDAD7);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color background = Color(0xFFFBF9F6);
  static const Color onBackground = Color(0xFF1B1C1A);
  static const Color surface = Color(0xFFFBF9F6);
  static const Color surfaceDim = Color(0xFFDBDAD7);
  static const Color surfaceBright = Color(0xFFFBF9F6);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF5F3F0);
  static const Color surfaceContainer = Color(0xFFEFEEEB);
  static const Color surfaceContainerHigh = Color(0xFFEAE8E5);
  static const Color surfaceContainerHighest = Color(0xFFE4E2DF);
  static const Color onSurface = Color(0xFF1B1C1A);
  static const Color surfaceVariant = Color(0xFFDCE5DE);
  static const Color onSurfaceVariant = Color(0xFF414944);
  static const Color outline = Color(0xFF717974);
  static const Color outlineVariant = Color(0xFFC0C8C3);

  static const Color inverseSurface = Color(0xFF30312F);
  static const Color inverseOnSurface = Color(0xFFF2F0ED);
  static const Color inversePrimary = Color(0xFFA0D1BB);
}

/// Spacing & shape tokens from DESIGN.md (4px base grid).
abstract final class NShopSpacing {
  static const double gutterXs = 4;
  static const double gutterSm = 8;
  static const double gutterMd = 12;
  static const double gutterLg = 16;
  static const double gutterXl = 24;
  static const double section = 32;
  static const double pageMargin = 20;

  static const double radiusSm = 2;
  static const double radius = 4;
  static const double radiusLg = 8;
  static const double radiusXl = 12;
  static const double radiusFull = 9999;

  static const double borderWidth = 1.5;
}

/// Motion durations and curves from DESIGN.md.
abstract final class NShopMotion {
  static const Duration stateChange = Duration(milliseconds: 120);
  static const Duration springPop = Duration(milliseconds: 240);
  static const Duration surfaceEnter = Duration(milliseconds: 280);
  static const Duration drawerSlide = Duration(milliseconds: 320);
  static const Duration cardEnter = Duration(milliseconds: 400);
  static const Duration heroSettle = Duration(milliseconds: 560);
  static const Duration staggerStep = Duration(milliseconds: 55);

  static const Curve easeStateChange = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve easeSpringPop = Cubic(0.34, 1.56, 0.64, 1.0);
  static const Curve easeDrawerSlide = Cubic(0.16, 1.0, 0.3, 1.0);
}

/// Typography tokens: Playfair (editorial serif), Poppins (UI/body), Red Hat Mono (prices/SKUs).
abstract final class NShopTextStyles {
  static TextStyle get displayLg => GoogleFonts.playfair(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        height: 44 / 40,
        letterSpacing: -0.75,
        color: NShopColors.onSurface,
      );

  static TextStyle get displayLgMobile => GoogleFonts.playfair(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 36 / 32,
        letterSpacing: -0.5,
        color: NShopColors.onSurface,
      );

  static TextStyle get headlineLg => GoogleFonts.playfair(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 34 / 28,
        letterSpacing: -0.35,
        color: NShopColors.onSurface,
      );

  static TextStyle get headlineMd => GoogleFonts.playfair(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 28 / 22,
        letterSpacing: -0.2,
        color: NShopColors.onSurface,
      );

  static TextStyle get headlineSm => GoogleFonts.playfair(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        letterSpacing: -0.1,
        color: NShopColors.onSurface,
      );

  static TextStyle get titleMd => GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 22 / 16,
        letterSpacing: 0,
        color: NShopColors.onSurface,
      );

  static TextStyle get bodyLg => GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
        letterSpacing: 0,
        color: NShopColors.onSurface,
      );

  static TextStyle get bodyMd => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        letterSpacing: 0,
        color: NShopColors.onSurface,
      );

  static TextStyle get bodySm => GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 16 / 12,
        letterSpacing: 0.1,
        color: NShopColors.onSurfaceVariant,
      );

  static TextStyle get labelLg => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 18 / 14,
        letterSpacing: 0.1,
        color: NShopColors.onSurface,
      );

  static TextStyle get labelMd => GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: 0.2,
        color: NShopColors.onSurface,
      );

  static TextStyle get labelSm => GoogleFonts.redHatMono(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 14 / 12,
        letterSpacing: 0.5,
        color: NShopColors.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle get monoMd => GoogleFonts.redHatMono(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        letterSpacing: 0,
        color: NShopColors.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle get monoHeadlineSm => GoogleFonts.redHatMono(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        letterSpacing: -0.1,
        color: NShopColors.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle get monoHeadlineMd => GoogleFonts.redHatMono(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 28 / 22,
        letterSpacing: -0.2,
        color: NShopColors.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

ThemeData buildNShopTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: NShopColors.surface,
    colorScheme: const ColorScheme.light(
      primary: NShopColors.primary,
      onPrimary: NShopColors.onPrimary,
      primaryContainer: NShopColors.primaryContainer,
      onPrimaryContainer: NShopColors.onPrimaryContainer,
      secondary: NShopColors.secondary,
      onSecondary: NShopColors.onSecondary,
      secondaryContainer: NShopColors.secondaryContainer,
      onSecondaryContainer: NShopColors.onSecondaryContainer,
      tertiary: NShopColors.tertiary,
      onTertiary: NShopColors.onTertiary,
      error: NShopColors.error,
      onError: NShopColors.onError,
      errorContainer: NShopColors.errorContainer,
      onErrorContainer: NShopColors.onErrorContainer,
      surface: NShopColors.surface,
      onSurface: NShopColors.onSurface,
      onSurfaceVariant: NShopColors.onSurfaceVariant,
      outline: NShopColors.outline,
      outlineVariant: NShopColors.outlineVariant,
    ),
    dividerColor: NShopColors.outlineVariant,
    appBarTheme: const AppBarTheme(
      backgroundColor: NShopColors.surface,
      foregroundColor: NShopColors.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: NShopColors.surfaceContainerLowest,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NShopSpacing.radius),
        side: const BorderSide(
          color: NShopColors.outlineVariant,
          width: NShopSpacing.borderWidth,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: NShopColors.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: NShopSpacing.gutterLg,
        vertical: NShopSpacing.gutterMd,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(NShopSpacing.radius),
        borderSide: const BorderSide(
          color: NShopColors.outlineVariant,
          width: NShopSpacing.borderWidth,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(NShopSpacing.radius),
        borderSide: const BorderSide(
          color: NShopColors.outlineVariant,
          width: NShopSpacing.borderWidth,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(NShopSpacing.radius),
        borderSide: const BorderSide(
          color: NShopColors.primary,
          width: NShopSpacing.borderWidth,
        ),
      ),
    ),
  );
}
