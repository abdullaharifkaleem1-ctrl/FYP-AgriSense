import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'l10n.dart';

/// AgriSense palette: deep botanical teal-green with a fresh mint accent and
/// warm mango / coral highlights (matches the glassmorphism showcase design).
class AppColors {
  AppColors._();

  static const bg = Color(0xFF04120E);
  static const mint = Color(0xFF7EE8B1);
  static const mintDeep = Color(0xFF2FB98A);
  static const mango = Color(0xFFFFB23E);
  static const coral = Color(0xFFFF8A6B);
  static const sky = Color(0xFF86C8FF);
  static const rose = Color(0xFFF08FB5);
  static const violet = Color(0xFFB69CFF);

  static const text = Color(0xFFF3FAF6);
  static const muted = Color(0xFFB5CCC1);
  static const hint = Color(0xFF7F9A8E);

  /// Dark text colour used on top of mint buttons.
  static const ink = Color(0xFF03271B);

  // Legacy names used by older screens.
  static const lime = mint;
  static const green = mintDeep;
}

class AppText {
  AppText._();

  /// Headings, numbers and brand moments.
  static TextStyle display(
    double size, {
    FontWeight weight = FontWeight.w700,
    double? height,
    double? letterSpacing,
    Color? color,
  }) =>
      (AppLang.instance.isUrdu
      ? GoogleFonts.notoNaskhArabic
      : GoogleFonts.plusJakartaSans)(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        color: color ?? AppColors.text,
      );

  /// Body copy.
  static TextStyle body(
    double size, {
    FontWeight weight = FontWeight.w400,
    double? height,
    Color? color,
  }) =>
      (AppLang.instance.isUrdu
      ? GoogleFonts.notoNaskhArabic
      : GoogleFonts.inter)(
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color ?? AppColors.muted,
      );
}

ThemeData buildAppTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.mint,
      secondary: AppColors.mintDeep,
      surface: const Color(0xFF0C241C),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.text,
      elevation: 0,
      centerTitle: false,
    ),
    dividerColor: const Color(0x1FFFFFFF),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF123A2D),
      contentTextStyle: const TextStyle(color: AppColors.text),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0x14FFFFFF),
      hintStyle: const TextStyle(color: AppColors.hint),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0x35FFFFFF)),
      ),
    ),
    textTheme:
        (AppLang.instance.isUrdu
                ? GoogleFonts.notoNaskhArabicTextTheme(base.textTheme)
                : GoogleFonts.interTextTheme(base.textTheme))
            .apply(bodyColor: AppColors.text, displayColor: AppColors.text),
  );
}
