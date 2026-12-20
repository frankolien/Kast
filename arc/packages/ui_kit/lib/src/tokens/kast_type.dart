import 'package:flutter/material.dart';

abstract final class KastType {
  static const family = 'Inter';
  static const package = 'kast_ui_kit';

  static TextTheme textTheme(Color color) => TextTheme(
    displayLarge: TextStyle(fontSize: 52, height: 1.1, fontWeight: FontWeight.w500, letterSpacing: -1, color: color),
    displayMedium: TextStyle(fontSize: 44, height: 1.1, fontWeight: FontWeight.w400, letterSpacing: -1, color: color),
    headlineMedium: TextStyle(
      fontSize: 32,
      height: 1.2,
      fontWeight: FontWeight.w500,
      letterSpacing: -0.5,
      color: color,
    ),
    titleLarge: TextStyle(fontSize: 20, height: 1.3, fontWeight: FontWeight.w500, color: color),
    titleMedium: TextStyle(fontSize: 18, height: 1.3, fontWeight: FontWeight.w500, color: color),
    bodyLarge: TextStyle(fontSize: 17, height: 1.35, color: color),
    bodyMedium: TextStyle(fontSize: 15, height: 1.35, color: color),
    labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: color),
    labelMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color),
    bodySmall: TextStyle(fontSize: 13, height: 1.3, color: color),
  );

  static const tabular = [FontFeature.tabularFigures()];
}
