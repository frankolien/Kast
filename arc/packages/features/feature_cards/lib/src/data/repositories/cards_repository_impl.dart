import 'package:feature_cards/src/data/datasources/cards_local_data_source.dart';
import 'package:feature_cards/src/data/datasources/cards_remote_data_source.dart';
import 'package:feature_cards/src/data/dtos/card_dto.dart';
import 'package:feature_cards/src/domain/entities/payment_card.dart';
import 'package:feature_cards/src/domain/repositories/cards_repository.dart';
import 'package:kast_api_client/kast_api_client.dart';
import 'package:kast_core/kast_core.dart';

class CardsRepositoryImpl implements CardsRepository {
  const CardsRepositoryImpl(this._remote, this._local);

  final CardsRemoteDataSource _remote;
  final CardsLocalDataSource _local;

  @override
  Future<List<PaymentCard>?> cached() async => _local.read()?.map((d) => d.toEntity()).nonNulls.toList();

  @override
  Future<Result<List<PaymentCard>>> getCards() => guard(() async {
    final dtos = await _remote.getCards();
    await _local.write(dtos);
    return dtos.map((d) => d.toEntity()).nonNulls.toList();
  });

  @override
  Future<Result<PaymentCard>> freeze(String cardId) => _change(() => _remote.freeze(cardId));

  @override
  Future<Result<PaymentCard>> unfreeze(String cardId) => _change(() => _remote.unfreeze(cardId));

  Future<Result<PaymentCard>> _change(Future<CardDto> Function() call) => guard(() async {
    final dto = await call();
    await _local.upsert(dto);
    final card = dto.toEntity();
    if (card == null) throw StateError('Unknown card shape: ${dto.json}');
    return card;
  });
}
