import 'package:feature_cards/src/domain/entities/payment_card.dart';

class CardDto {
  const CardDto(this.json);

  final Map<String, Object?> json;

  PaymentCard? toEntity() {
    final kind = switch (json['kind']) {
      'virtual' => CardKind.virtual,
      'physical' => CardKind.physical,
      'single_use' => CardKind.singleUse,
      _ => null,
    };
    final status = switch (json['status']) {
      'active' => CardStatus.active,
      'frozen' => CardStatus.frozen,
      'cancelled' => CardStatus.cancelled,
      _ => null,
    };
    if (kind == null || status == null) return null;
    return PaymentCard(
      id: json['id']! as String,
      kind: kind,
      status: status,
      last4: json['last4']! as String,
      label: (json['label'] as String?) ?? 'Card',
      network: (json['network'] as String?) ?? 'visa',
      expiry: (json['expiry'] as String?) ?? '',
    );
  }
}
