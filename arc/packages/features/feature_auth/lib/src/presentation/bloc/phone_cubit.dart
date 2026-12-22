import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:feature_auth/src/domain/entities/country.dart';
import 'package:feature_auth/src/domain/entities/otp_challenge.dart';
import 'package:feature_auth/src/domain/repositories/auth_repository.dart';
import 'package:kast_core/kast_core.dart';

final class PhoneState extends Equatable {
  const PhoneState({
    this.country = Country.nigeria,
    this.national = '',
    this.busy = false,
    this.failure,
    this.sent,
  });

  final Country country;
  final String national;
  final bool busy;
  final Failure? failure;
  final OtpChallenge? sent;

  bool get canSubmit => !busy && national.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp('^0+'), '').length >= 6;

  @override
  List<Object?> get props => [country, national, busy, failure, sent];
}

class PhoneCubit extends Cubit<PhoneState> {
  PhoneCubit(this._repo, this.flow) : super(const PhoneState());

  final AuthRepository _repo;
  final PhoneFlow flow;

  void countryChanged(Country country) => emit(PhoneState(country: country, national: state.national));

  void numberChanged(String national) => emit(PhoneState(country: state.country, national: national));

  Future<void> submit() async {
    if (!state.canSubmit) return;
    final (country, national) = (state.country, state.national);
    emit(PhoneState(country: country, national: national, busy: true));
    final result = await _repo.sendCode(phone: country.e164(national), flow: flow);
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => PhoneState(country: country, national: national, sent: value),
      Err(:final failure) => PhoneState(country: country, national: national, failure: failure),
    });
  }
}
