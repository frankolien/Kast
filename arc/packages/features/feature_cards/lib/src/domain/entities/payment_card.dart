import 'package:equatable/equatable.dart';

enum CardKind { virtual, physical, singleUse }

enum CardStatus { active, frozen, cancelled }

class PaymentCard extends Equatable {
  const PaymentCard({
    required this.id,
    required this.kind,
    required this.status,
    required this.last4,
    required this.label,
    required this.network,
    required this.expiry,
  });

  final String id;
  final CardKind kind;
  final CardStatus status;
  final String last4;
  final String label;
  final String network;

  final String expiry;

  bool get isFrozen => status == CardStatus.frozen;

  @override
  List<Object?> get props => [id, kind, status, last4, label, network, expiry];
}
