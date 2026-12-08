import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_fonts.dart';

abstract final class AppTheme {
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.shmaghRed,
      primary: AppColors.shmaghRed,
      secondary: AppColors.oliveGreen,
      surface: AppColors.shmaghWhite,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.shmaghWhite,
      fontFamily: kAppFontFamily.isEmpty ? null : kAppFontFamily,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.shmaghRed,
        foregroundColor: AppColors.shmaghWhite,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.shmaghWhite),
        actionsIconTheme: IconThemeData(color: AppColors.shmaghWhite),
        titleTextStyle: TextStyle(
          color: AppColors.shmaghWhite,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
