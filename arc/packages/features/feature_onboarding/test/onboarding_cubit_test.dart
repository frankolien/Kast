import 'package:bloc_test/bloc_test.dart';
import 'package:feature_onboarding/feature_onboarding.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:kast_core/kast_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements OnboardingRepository {}

class _MockStorage extends Mock implements Storage {}

void main() {
  late _MockRepo repo;

  setUpAll(() => registerFallbackValue(OnboardingStep.biometrics));

  setUp(() {
    final storage = _MockStorage();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    HydratedBloc.storage = storage;
    repo = _MockRepo();
  });

  blocTest<OnboardingCubit, OnboardingState>(
    'load asks the server where the user is',
    build: () {
      when(() => repo.current()).thenAnswer((_) async => const Ok(OnboardingStep.kastTag));
      return OnboardingCubit(repo);
    },
    act: (c) => c.load(),
    expect: () => [const OnboardingState(busy: true), const OnboardingState(step: OnboardingStep.kastTag)],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'completing a step moves to the one the server returns',
    build: () {
      when(() => repo.complete(OnboardingStep.terms)).thenAnswer((_) async => const Ok(OnboardingStep.kyc));
      return OnboardingCubit(repo);
    },
    seed: () => const OnboardingState(step: OnboardingStep.terms),
    act: (c) => c.complete(OnboardingStep.terms),
    expect: () => [
      const OnboardingState(step: OnboardingStep.terms, busy: true),
      const OnboardingState(step: OnboardingStep.kyc),
    ],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'a failure keeps the user on the same step',
    build: () {
      when(() => repo.skip(OnboardingStep.biometrics)).thenAnswer((_) async => const Err(Network()));
      return OnboardingCubit(repo);
    },
    seed: () => const OnboardingState(step: OnboardingStep.biometrics),
    act: (c) => c.skip(OnboardingStep.biometrics),
    expect: () => [
      const OnboardingState(step: OnboardingStep.biometrics, busy: true),
      const OnboardingState(step: OnboardingStep.biometrics, failure: Network()),
    ],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'ignores a step the user is not on, like a double tap after moving on',
    build: () => OnboardingCubit(repo),
    seed: () => const OnboardingState(step: OnboardingStep.contacts),
    act: (c) => c.complete(OnboardingStep.kastTag),
    expect: () => <OnboardingState>[],
    verify: (_) => verifyNever(() => repo.complete(any())),
  );

  test('remembers the step across restarts', () {
    final cubit = OnboardingCubit(repo);
    const state = OnboardingState(step: OnboardingStep.kyc);
    expect(cubit.fromJson(cubit.toJson(state)!), state);
  });
}
