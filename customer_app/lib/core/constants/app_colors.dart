import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF0D5FBF);
  static const primaryDark = Color(0xFF0A3F8A);
  static const primaryLight = Color(0xFF2196F3);
  static const sky = Color(0xFF00A8FF);
  static const accent = Color(0xFFFFB400);
  static const success = Color(0xFF2EAD5B);
  static const danger = Color(0xFFE5484D);
  static const warning = Color(0xFFF59E0B);
  static const white = Colors.white; // Fixed missing white

  static const lightBg = Color(0xFFF8FBFF);
  static const lightSurface = Colors.white;
  static const lightText = Color(0xFF0B1F3A);
  static const lightMuted = Color(0xFF6B7C93);
  static const lightBorder = Color(0xFFE1EBF7);

  static const darkBg = Color(0xFF061327);
  static const darkSurface = Color(0xFF0C2244);
  static const darkText = Colors.white;
  static const darkMuted = Color(0xFF9FB3CC);
  static const darkBorder = Color(0xFF1B3A66);
  static const darkPrimary = Color(0xFF2D8CFF);

  static const oceanGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const gradient = oceanGradient; // Alias for gradient error

  static const bannerGradient = LinearGradient(
    colors: [primaryDark, sky],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
