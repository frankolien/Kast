import 'package:dio/dio.dart';
import 'package:feature_home/src/data/datasources/accounts_local_data_source.dart';
import 'package:feature_home/src/data/datasources/accounts_remote_data_source.dart';
import 'package:feature_home/src/data/repositories/accounts_repository_impl.dart';
import 'package:feature_home/src/domain/repositories/accounts_repository.dart';
import 'package:feature_home/src/domain/usecases/get_accounts.dart';
import 'package:feature_home/src/presentation/bloc/balance_visibility_cubit.dart';
import 'package:feature_home/src/presentation/bloc/home_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:kast_local_store/kast_local_store.dart';

const homeCacheBox = 'home_cache';

void registerHomeFeature(GetIt sl, {required JsonBox cache}) {
  sl
    ..registerLazySingleton<AccountsRepository>(
      () => AccountsRepositoryImpl(AccountsRemoteDataSource(sl<Dio>()), AccountsLocalDataSource(cache)),
    )
    ..registerLazySingleton(() => GetAccounts(sl()))
    ..registerFactory(() => HomeCubit(sl()))
    ..registerLazySingleton(BalanceVisibilityCubit.new);
}
