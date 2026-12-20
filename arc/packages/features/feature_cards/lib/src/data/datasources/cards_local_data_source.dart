import 'package:feature_cards/src/data/dtos/card_dto.dart';
import 'package:kast_local_store/kast_local_store.dart';

class CardsLocalDataSource {
  const CardsLocalDataSource(this._box);

  final JsonBox _box;
  static const _key = 'cards';

  List<CardDto>? read() {
    final raw = _box.read(_key);
    if (raw is! List) return null;
    return [for (final item in raw) CardDto(Map<String, Object?>.from(item as Map))];
  }

  Future<void> write(List<CardDto> cards) => _box.write(_key, [for (final c in cards) c.json]);

  Future<void> upsert(CardDto card) async {
    final cards = read() ?? [];
    final i = cards.indexWhere((c) => c.json['id'] == card.json['id']);
    if (i == -1) {
      cards.add(card);
    } else {
      cards[i] = card;
    }
    await write(cards);
  }
}
