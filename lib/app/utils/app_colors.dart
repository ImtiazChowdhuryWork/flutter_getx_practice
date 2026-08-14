// ============================================================================
// app_colors.dart — every color used in the app, in one place.
//
// WHY: if the "brand" color ever needs to change, you edit it here once
// instead of hunting through every widget file. Widgets import this class
// and reference AppColors.primary etc. instead of hard-coding Color(0x...)
// values inline.
// ============================================================================
import 'package:flutter/material.dart';

class AppColors {
  AppColors._(); // private constructor: this class is never instantiated,
  // it's just a namespace for static constants (like an enum of colors).

  static const Color primary = Color(0xFF4F46E5);
  static const Color background = Color(0xFFF5F6FA);
  static const Color textDark = Color(0xFF1F2937);
  static const Color textLight = Color(0xFF6B7280);
  static const Color error = Color(0xFFDC2626);
  static const Color white = Colors.white;
}
