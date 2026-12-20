import 'package:feature_cards/src/domain/entities/payment_card.dart';
import 'package:kast_core/kast_core.dart';

abstract interface class CardsRepository {
  Future<List<PaymentCard>?> cached();

  Future<Result<List<PaymentCard>>> getCards();

  Future<Result<PaymentCard>> freeze(String cardId);

  Future<Result<PaymentCard>> unfreeze(String cardId);
}
