import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:feature_auth/src/domain/entities/otp_challenge.dart';
import 'package:feature_auth/src/domain/repositories/auth_repository.dart';
import 'package:kast_core/kast_core.dart';

final class OtpState extends Equatable {
  const OtpState({required this.challenge, this.busy = false, this.failure, this.verified = false});

  final OtpChallenge challenge;
  final bool busy;
  final Failure? failure;
  final bool verified;

  @override
  List<Object?> get props => [challenge, busy, failure, verified];
}

class OtpCubit extends Cubit<OtpState> {
  OtpCubit(this._repo, OtpChallenge challenge) : super(OtpState(challenge: challenge));

  final AuthRepository _repo;

  Future<void> verify(String code) async {
    if (state.busy || state.verified) return;
    emit(OtpState(challenge: state.challenge, busy: true));
    final result = await _repo.verifyCode(challengeId: state.challenge.id, code: code);
    if (isClosed) return;
    emit(switch (result) {
      Ok() => OtpState(challenge: state.challenge, verified: true),
      Err(:final failure) => OtpState(challenge: state.challenge, failure: failure),
    });
  }

  Future<void> resend() async {
    if (state.busy) return;
    emit(OtpState(challenge: state.challenge, busy: true));
    final result = await _repo.sendCode(phone: state.challenge.phone, flow: state.challenge.flow);
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => OtpState(challenge: value),
      Err(:final failure) => OtpState(challenge: state.challenge, failure: failure),
    });
  }
}
