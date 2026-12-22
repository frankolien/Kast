import 'package:flutter/material.dart';
import 'package:kast_ui_kit/src/tokens/kast_colors.dart';
import 'package:kast_ui_kit/src/tokens/kast_space.dart';
import 'package:kast_ui_kit/src/tokens/kast_type.dart';

abstract final class KastTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: KastPalette.textPrimary,
      onPrimary: KastPalette.bg,
      secondary: KastPalette.mint,
      onSecondary: KastPalette.bg,
      error: KastPalette.danger,
      surface: KastPalette.tile,
      onSurface: KastPalette.textPrimary,
      onSurfaceVariant: KastPalette.textSecondary,
      surfaceContainerHighest: KastPalette.tileHigh,
    );
    final text = KastType.textTheme(KastPalette.textPrimary);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      fontFamily: 'packages/${KastType.package}/${KastType.family}',
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: KastPalette.bg,
      textTheme: text,
      extensions: const [KastColors.dark],
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: KastPalette.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: text.titleMedium,
      ),
      cardTheme: CardThemeData(
        color: KastPalette.tile,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KastRadius.card)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: KastPalette.textPrimary,
          foregroundColor: KastPalette.bg,
          disabledBackgroundColor: KastPalette.tileHigh,
          disabledForegroundColor: KastPalette.textSecondary,
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: KastPalette.tileHigh,
        contentTextStyle: text.bodyMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KastRadius.tile)),
      ),
      dividerTheme: const DividerThemeData(color: KastPalette.tileHigh, space: 1, thickness: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: KastPalette.textPrimary),
    );
  }
}
