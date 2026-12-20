import 'package:feature_cards/src/domain/entities/payment_card.dart';
import 'package:feature_cards/src/domain/repositories/cards_repository.dart';
import 'package:kast_core/kast_core.dart';

class GetCards {
  const GetCards(this._repo);

  final CardsRepository _repo;

  Future<List<PaymentCard>?> cached() => _repo.cached();

  Future<Result<List<PaymentCard>>> call() => _repo.getCards();
}

class FreezeCard {
  const FreezeCard(this._repo);

  final CardsRepository _repo;

  Future<Result<PaymentCard>> call(String cardId) => _repo.freeze(cardId);
}

class UnfreezeCard {
  const UnfreezeCard(this._repo);

  final CardsRepository _repo;

  Future<Result<PaymentCard>> call(String cardId) => _repo.unfreeze(cardId);
}
