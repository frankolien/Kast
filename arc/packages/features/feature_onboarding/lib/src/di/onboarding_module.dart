import 'package:dio/dio.dart';
import 'package:feature_onboarding/src/data/onboarding_repository_impl.dart';
import 'package:feature_onboarding/src/domain/repositories/onboarding_repository.dart';
import 'package:feature_onboarding/src/presentation/bloc/onboarding_cubit.dart';
import 'package:get_it/get_it.dart';

void registerOnboardingFeature(GetIt sl) {
  sl
    ..registerLazySingleton<OnboardingRepository>(() => OnboardingRepositoryImpl(sl<Dio>()))
    ..registerLazySingleton<OnboardingCubit>(() => OnboardingCubit(sl()), dispose: (c) => c.close());
}
