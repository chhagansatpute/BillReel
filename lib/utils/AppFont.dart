import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'AppColor.dart';

/// Responsive application typography styles based on screen width.
abstract final class AppFont {
  static const double _designWidth = 375.0;
  static const double _minScale = 0.85;
  static const double _maxScale = 1.25;

  /// Returns a screen-width-aware scale factor clamped for readability.
  static double scaleFactor(BuildContext context) {
    final width = MediaQuery.maybeSizeOf(context)?.width ?? _designWidth;
    return (width / _designWidth).clamp(_minScale, _maxScale);
  }

  /// Scales [fontSize] proportionally to the current mobile screen width.
  static double sp(BuildContext context, double fontSize) {
    return fontSize * scaleFactor(context);
  }

  /// Display 32 · Plus Jakarta Sans ExtraBold (800).
  static TextStyle display(
    BuildContext context, {
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) {
    return _scaled(
      context: context,
      baseSize: 32,
      defaultWeight: FontWeight.w800,
      defaultColor: AppColor.ink,
      fontFamily: GoogleFonts.plusJakartaSans,
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Title 24 · Plus Jakarta Sans Bold (700).
  static TextStyle title(
    BuildContext context, {
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) {
    return _scaled(
      context: context,
      baseSize: 24,
      defaultWeight: FontWeight.w700,
      defaultColor: AppColor.ink,
      fontFamily: GoogleFonts.plusJakartaSans,
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Heading 18 · Plus Jakarta Sans SemiBold (600).
  static TextStyle heading(
    BuildContext context, {
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) {
    return _scaled(
      context: context,
      baseSize: 18,
      defaultWeight: FontWeight.w600,
      defaultColor: AppColor.ink,
      fontFamily: GoogleFonts.plusJakartaSans,
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Body 15 · Inter Regular (400).
  static TextStyle body(
    BuildContext context, {
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) {
    return _scaled(
      context: context,
      baseSize: 15,
      defaultWeight: FontWeight.w400,
      defaultColor: AppColor.ink,
      fontFamily: GoogleFonts.inter,
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Caption 12 · Inter Medium (500).
  static TextStyle caption(
    BuildContext context, {
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) {
    return _scaled(
      context: context,
      baseSize: 12,
      defaultWeight: FontWeight.w500,
      defaultColor: AppColor.muted,
      fontFamily: GoogleFonts.inter,
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Builds a responsive Material [TextTheme] using the app typography scale.
  static TextTheme textTheme(BuildContext context) {
    return TextTheme(
      displaySmall: display(context),
      headlineMedium: title(context),
      titleMedium: heading(context),
      bodyMedium: body(context),
      labelMedium: caption(context),
    );
  }

  static TextStyle _scaled({
    required BuildContext context,
    required double baseSize,
    required FontWeight defaultWeight,
    required Color defaultColor,
    required TextStyle Function({
      Color? color,
      double? fontSize,
      FontWeight? fontWeight,
      double? height,
      double? letterSpacing,
    }) fontFamily,
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) {
    return fontFamily(
      color: color ?? defaultColor,
      fontSize: sp(context, baseSize),
      fontWeight: fontWeight ?? defaultWeight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }
}
