import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Short theme-aware color getters:  context.surface, context.muted ...
extension ThemeX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? AppColors.darkBg : AppColors.lightBg;
  Color get surface => isDark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get textColor => isDark ? AppColors.darkText : AppColors.lightText;
  Color get muted => isDark ? AppColors.darkMuted : AppColors.lightMuted;
  Color get border => isDark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get primary => isDark ? AppColors.darkPrimary : AppColors.primary;
  TextTheme get tt => Theme.of(this).textTheme;
}
