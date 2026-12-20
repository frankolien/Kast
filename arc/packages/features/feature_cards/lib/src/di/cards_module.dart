import 'package:dio/dio.dart';
import 'package:feature_cards/src/data/datasources/cards_local_data_source.dart';
import 'package:feature_cards/src/data/datasources/cards_remote_data_source.dart';
import 'package:feature_cards/src/data/repositories/cards_repository_impl.dart';
import 'package:feature_cards/src/domain/repositories/cards_repository.dart';
import 'package:feature_cards/src/domain/usecases/card_usecases.dart';
import 'package:feature_cards/src/presentation/bloc/cards_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:kast_local_store/kast_local_store.dart';

const cardsCacheBox = 'cards_cache';

void registerCardsFeature(GetIt sl, {required JsonBox cache}) {
  sl
    ..registerLazySingleton<CardsRepository>(
      () => CardsRepositoryImpl(CardsRemoteDataSource(sl<Dio>()), CardsLocalDataSource(cache)),
    )
    ..registerLazySingleton(() => GetCards(sl()))
    ..registerLazySingleton(() => FreezeCard(sl()))
    ..registerLazySingleton(() => UnfreezeCard(sl()))
    ..registerFactory(() => CardsBloc(sl(), sl(), sl()));
}
