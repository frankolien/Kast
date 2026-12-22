import 'package:dio/dio.dart';
import 'package:feature_onboarding/src/domain/entities/onboarding_step.dart';
import 'package:feature_onboarding/src/domain/repositories/onboarding_repository.dart';
import 'package:kast_api_client/kast_api_client.dart';
import 'package:kast_core/kast_core.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Result<OnboardingStep>> current() => guard(() async {
    final res = await _dio.get<Map<String, Object?>>('/ums/v1/me');
    return _stepOf(res.data!);
  });

  @override
  Future<Result<OnboardingStep>> complete(OnboardingStep step) => _move('complete', step);

  @override
  Future<Result<OnboardingStep>> skip(OnboardingStep step) => _move('skip', step);

  Future<Result<OnboardingStep>> _move(String action, OnboardingStep step) => guard(() async {
    final res = await _dio.post<Map<String, Object?>>('/ums/v1/me/onboarding/$action', data: {'step': step.wire});
    return _stepOf(res.data!);
  });

  OnboardingStep _stepOf(Map<String, Object?> user) => OnboardingStep.fromWire(user['onboarding_step']! as String);
}
