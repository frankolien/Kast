import 'package:dio/dio.dart';
import 'package:feature_cards/src/data/dtos/card_dto.dart';

class CardsRemoteDataSource {
  const CardsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<CardDto>> getCards() async {
    final res = await _dio.get<Map<String, Object?>>('/cms/v1/cards');
    return [for (final item in res.data!['data']! as List<Object?>) CardDto(item! as Map<String, Object?>)];
  }

  Future<CardDto> freeze(String id) => _post('/cms/v1/cards/$id/freeze');

  Future<CardDto> unfreeze(String id) => _post('/cms/v1/cards/$id/unfreeze');

  Future<CardDto> _post(String path) async {
    final res = await _dio.post<Map<String, Object?>>(path);
    return CardDto(res.data!);
  }
}
