import 'package:flutter/material.dart';

abstract final class KastPalette {
  static const bg = Color(0xFF0E0F0F);

  static const bgGlow = Color(0xFF2B2F2F);
  static const tile = Color(0xFF1E2020);
  static const tileHigh = Color(0xFF2A2C2C);
  static const navBar = Color(0xFF181A1A);
  static const textPrimary = Color(0xFFF2F2F2);
  static const textSecondary = Color(0xFF8E9292);
  static const mint = Color(0xFF43D4AE);
  static const danger = Color(0xFFF0626A);
  static const dangerBg = Color(0xFF3A1D20);
  static const cardGold = Color(0xFFC9A24A);
}

@immutable
class KastColors extends ThemeExtension<KastColors> {
  const KastColors({
    required this.tile,
    required this.tileHigh,
    required this.muted,
    required this.mint,
    required this.danger,
    required this.dangerBg,
    required this.cardGold,
  });

  static const dark = KastColors(
    tile: KastPalette.tile,
    tileHigh: KastPalette.tileHigh,
    muted: KastPalette.textSecondary,
    mint: KastPalette.mint,
    danger: KastPalette.danger,
    dangerBg: KastPalette.dangerBg,
    cardGold: KastPalette.cardGold,
  );

  final Color tile;
  final Color tileHigh;

  final Color muted;

  final Color mint;
  final Color danger;
  final Color dangerBg;
  final Color cardGold;

  Color get success => mint;

  @override
  KastColors copyWith({
    Color? tile,
    Color? tileHigh,
    Color? muted,
    Color? mint,
    Color? danger,
    Color? dangerBg,
    Color? cardGold,
  }) => KastColors(
    tile: tile ?? this.tile,
    tileHigh: tileHigh ?? this.tileHigh,
    muted: muted ?? this.muted,
    mint: mint ?? this.mint,
    danger: danger ?? this.danger,
    dangerBg: dangerBg ?? this.dangerBg,
    cardGold: cardGold ?? this.cardGold,
  );

  @override
  KastColors lerp(KastColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return KastColors(
      tile: l(tile, other.tile),
      tileHigh: l(tileHigh, other.tileHigh),
      muted: l(muted, other.muted),
      mint: l(mint, other.mint),
      danger: l(danger, other.danger),
      dangerBg: l(dangerBg, other.dangerBg),
      cardGold: l(cardGold, other.cardGold),
    );
  }
}

extension KastColorsX on BuildContext {
  KastColors get kastColors => Theme.of(this).extension<KastColors>()!;
}
