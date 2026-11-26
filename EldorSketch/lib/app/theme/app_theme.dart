import 'package:flutter/material.dart';

class AppColors {
  static const forest = Color(0xFF172719);
  static const ivory = Color(0xFFF7F6F1);
  static const sage = Color(0xFFE1E8DC);
  static const border = Color(0xFFDDDCD4);
  static const muted = Color(0xFF5E6B5F);
  static const error = Color(0xFFB3261E);
}

class AppTheme {
  static const double radius = 14;

  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AppColors.forest,
      onPrimary: AppColors.ivory,
      secondary: AppColors.sage,
      onSecondary: AppColors.forest,
      surface: Colors.white,
      onSurface: AppColors.forest,
      error: AppColors.error,
      outline: AppColors.border,
    );
    OutlineInputBorder b(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide(color: c));
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.ivory,
      fontFamily: 'Inter',
      dividerColor: AppColors.border,
      drawerTheme: const DrawerThemeData(backgroundColor: AppColors.ivory),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: b(AppColors.border),
        enabledBorder: b(AppColors.border),
        focusedBorder: b(AppColors.forest),
        hintStyle: const TextStyle(color: AppColors.muted, fontSize: 14),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.forest,
        thumbColor: AppColors.forest,
        inactiveTrackColor: AppColors.sage,
      ),
    );
  }
}
