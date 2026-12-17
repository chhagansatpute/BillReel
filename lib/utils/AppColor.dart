import 'package:flutter/material.dart';

/// Application color palette constants.
abstract final class AppColor {
  /// Primary brand color used for buttons and links (`#5B3DF5`).
  static const Color primary = Color(0xFF5B3DF5);

  /// Darker primary shade used for pressed states (`#4527D6`).
  static const Color primaryDark = Color(0xFF4527D6);

  /// Soft primary tint used for chips and fills (`#EFEBFF`).
  static const Color primaryTint = Color(0xFFEFEBFF);

  /// Reward amber used for points and gifts (`#FFB020`).
  static const Color rewardAmber = Color(0xFFFFB020);

  /// Soft amber tint used for pending states (`#FFF4DB`).
  static const Color amberTint = Color(0xFFFFF4DB);

  /// Primary ink color used for text and reels (`#14142B`).
  static const Color ink = Color(0xFF14142B);

  /// Muted slate color used for secondary text (`#5E5C75`).
  static const Color muted = Color(0xFF5E5C75);

  /// Subtle line color used for borders (`#E6E4F0`).
  static const Color line = Color(0xFFE6E4F0);

  /// Background color used for the app canvas (`#F6F5FB`).
  static const Color background = Color(0xFFF6F5FB);

  /// Success green used for approved states (`#0F7A41`).
  static const Color success = Color(0xFF0F7A41);

  /// Soft green tint for success backgrounds (`#E3F6EC`).
  static const Color successTint = Color(0xFFE3F6EC);

  /// Danger red used for rejected and fraud states (`#B72833`).
  static const Color danger = Color(0xFFB72833);

  /// Soft red tint for danger backgrounds (`#FDE8EA`).
  static const Color dangerTint = Color(0xFFFDE8EA);
}
