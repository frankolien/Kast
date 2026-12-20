import 'dart:ui';

import 'package:feature_cards/src/domain/entities/payment_card.dart';
import 'package:flutter/material.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

class CardFace extends StatelessWidget {
  const CardFace({required this.card, super.key});

  final PaymentCard card;

  @override
  Widget build(BuildContext context) {
    final colors = context.kastColors;
    final text = Theme.of(context).textTheme;
    final onCard = text.bodyMedium?.copyWith(color: KastPalette.textPrimary);

    return Semantics(
      label: '${card.label} card ending ${card.last4}${card.isFrozen ? ', frozen' : ''}',
      child: AspectRatio(
        aspectRatio: 85.6 / 54,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(KastRadius.card),
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [const Color(0xFF2A2A2E), KastPalette.bg, colors.cardGold.withValues(alpha: 0.35)],
                    stops: const [0, 0.6, 1],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(KastSpace.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('KAST', style: text.titleLarge?.copyWith(color: colors.cardGold, letterSpacing: 2)),
                        const Spacer(),
                        Text(_kindLabel(card.kind), style: onCard),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      '••••  ${card.last4}',
                      style: text.titleLarge?.copyWith(color: KastPalette.textPrimary, fontFeatures: KastType.tabular),
                    ),
                    const SizedBox(height: KastSpace.sm),
                    Row(
                      children: [
                        Text(card.label, style: onCard),
                        const Spacer(),
                        Text(card.expiry, style: onCard),
                        const SizedBox(width: KastSpace.md),
                        Text(
                          card.network.toUpperCase(),
                          style: onCard?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (card.isFrozen)
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: ColoredBox(
                    color: const Color(0x55A8D8FF),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: KastSpace.sm,
                        children: [
                          const Icon(Icons.ac_unit, color: Colors.white),
                          Text('Frozen', style: text.titleMedium?.copyWith(color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _kindLabel(CardKind kind) => switch (kind) {
    CardKind.virtual => 'Virtual',
    CardKind.physical => 'Physical',
    CardKind.singleUse => 'Single-use',
  };
}
