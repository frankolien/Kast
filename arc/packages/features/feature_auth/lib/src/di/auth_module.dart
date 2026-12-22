import 'package:dio/dio.dart';
import 'package:feature_auth/src/data/repositories/auth_repository_impl.dart';
import 'package:feature_auth/src/domain/entities/otp_challenge.dart';
import 'package:feature_auth/src/domain/repositories/auth_repository.dart';
import 'package:feature_auth/src/presentation/bloc/auth_bloc.dart';
import 'package:feature_auth/src/presentation/bloc/otp_cubit.dart';
import 'package:feature_auth/src/presentation/bloc/phone_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:kast_api_client/kast_api_client.dart';
import 'package:kast_local_store/kast_local_store.dart';

void registerAuthFeature(GetIt sl) {
  final repo = AuthRepositoryImpl(sl<SecureStore>(), () => sl<Dio>());
  sl
    ..registerSingleton<AuthRepository>(repo)
    ..registerSingleton<SessionTokens>(repo)
    ..registerLazySingleton<AuthBloc>(() => AuthBloc(sl()), dispose: (bloc) => bloc.close())
    ..registerFactoryParam<PhoneCubit, PhoneFlow, void>((flow, _) => PhoneCubit(sl(), flow))
    ..registerFactoryParam<OtpCubit, OtpChallenge, void>((challenge, _) => OtpCubit(sl(), challenge));
}
