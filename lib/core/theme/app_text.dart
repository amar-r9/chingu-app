import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Type scale from the specs: size / line height in logical units.
/// Uses the native system font (SF Pro on iOS, Roboto on Android).
class AppText {
  static TextStyle _s(double size, double line, FontWeight w, Color c) =>
      TextStyle(fontSize: size, height: line / size, fontWeight: w, color: c);

  static final assistant = _s(17, 23, FontWeight.w400, AppColors.primaryText);
  static final user = _s(16, 22, FontWeight.w500, AppColors.primaryText);
  static final title = _s(16, 20, FontWeight.w600, AppColors.primaryText);
  static final cardTitle = _s(16, 20, FontWeight.w600, AppColors.primaryText);
  static final body = _s(14, 18, FontWeight.w400, AppColors.primaryText);
  static final cardDescription = _s(
    13,
    18,
    FontWeight.w400,
    AppColors.secondaryText,
  );
  static final button = _s(15, 19, FontWeight.w600, AppColors.primaryText);
  static final meta = _s(12, 16, FontWeight.w500, AppColors.secondaryText);
  static final eyebrow = _s(
    12,
    16,
    FontWeight.w500,
    AppColors.secondaryText,
  ).copyWith(letterSpacing: 0.4);
  static final composer = _s(16, 20, FontWeight.w400, AppColors.primaryText);
}
