import 'package:equatable/equatable.dart';
import 'package:feature_onboarding/src/domain/entities/onboarding_step.dart';
import 'package:feature_onboarding/src/domain/repositories/onboarding_repository.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:kast_core/kast_core.dart';

final class OnboardingState extends Equatable {
  const OnboardingState({this.step, this.busy = false, this.failure});

  final OnboardingStep? step;
  final bool busy;
  final Failure? failure;

  bool get isDone => step == OnboardingStep.done;

  @override
  List<Object?> get props => [step, busy, failure];
}

class OnboardingCubit extends HydratedCubit<OnboardingState> {
  OnboardingCubit(this._repo) : super(const OnboardingState());

  final OnboardingRepository _repo;

  Future<void> load() async {
    emit(OnboardingState(step: state.step, busy: true));
    _settle(await _repo.current());
  }

  Future<void> complete(OnboardingStep step) => _move(step, _repo.complete);

  Future<void> skip(OnboardingStep step) => _move(step, _repo.skip);

  void reset() => emit(const OnboardingState());

  Future<void> _move(OnboardingStep step, Future<Result<OnboardingStep>> Function(OnboardingStep) call) async {
    if (state.busy || state.step != step) return;
    emit(OnboardingState(step: step, busy: true));
    _settle(await call(step));
  }

  void _settle(Result<OnboardingStep> result) {
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => OnboardingState(step: value),
      Err(:final failure) => OnboardingState(step: state.step, failure: failure),
    });
  }

  @override
  OnboardingState? fromJson(Map<String, dynamic> json) {
    final step = json['step'];
    return step is String ? OnboardingState(step: OnboardingStep.fromWire(step)) : null;
  }

  @override
  Map<String, dynamic>? toJson(OnboardingState state) => {'step': state.step?.wire};
}
