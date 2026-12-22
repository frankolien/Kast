import 'package:bloc_test/bloc_test.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kast_core/kast_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements AuthRepository {}

final _challenge = OtpChallenge(
  id: 'c1',
  phone: '+2348012345678',
  flow: PhoneFlow.signUp,
  maskedPhone: '•••• 5678',
  resendAt: DateTime(2026),
  devCode: '123456',
);

void main() {
  late _MockRepo repo;

  setUpAll(() => registerFallbackValue(PhoneFlow.signUp));
  setUp(() => repo = _MockRepo());

  group('Country.e164', () {
    test('drops the trunk zero and spaces', () {
      expect(Country.nigeria.e164('0801 234 5678'), '+2348012345678');
    });
  });

  group('PhoneCubit', () {
    blocTest<PhoneCubit, PhoneState>(
      'needs at least six digits before it can continue',
      build: () => PhoneCubit(repo, PhoneFlow.signUp),
      act: (c) async {
        c.numberChanged('0801');
        await c.submit();
      },
      verify: (c) {
        expect(c.state.canSubmit, isFalse);
        verifyNever(() => repo.sendCode(phone: any(named: 'phone'), flow: any(named: 'flow')));
      },
    );

    blocTest<PhoneCubit, PhoneState>(
      'sends the full number and hands back the challenge',
      build: () {
        when(
          () => repo.sendCode(phone: '+2348012345678', flow: PhoneFlow.signUp),
        ).thenAnswer((_) async => Ok(_challenge));
        return PhoneCubit(repo, PhoneFlow.signUp);
      },
      seed: () => const PhoneState(national: '08012345678'),
      act: (c) => c.submit(),
      expect: () => [
        const PhoneState(national: '08012345678', busy: true),
        PhoneState(national: '08012345678', sent: _challenge),
      ],
    );

    blocTest<PhoneCubit, PhoneState>(
      'keeps the number and shows why when the server says no',
      build: () {
        when(
          () => repo.sendCode(phone: any(named: 'phone'), flow: any(named: 'flow')),
        ).thenAnswer((_) async => const Err(Server(code: 'phone_taken')));
        return PhoneCubit(repo, PhoneFlow.signUp);
      },
      seed: () => const PhoneState(national: '8012345678'),
      act: (c) => c.submit(),
      skip: 1,
      expect: () => [const PhoneState(national: '8012345678', failure: Server(code: 'phone_taken'))],
    );
  });

  group('OtpCubit', () {
    blocTest<OtpCubit, OtpState>(
      'a right code verifies',
      build: () {
        when(() => repo.verifyCode(challengeId: 'c1', code: '123456')).thenAnswer((_) async => const Ok(null));
        return OtpCubit(repo, _challenge);
      },
      act: (c) => c.verify('123456'),
      expect: () => [OtpState(challenge: _challenge, busy: true), OtpState(challenge: _challenge, verified: true)],
    );

    blocTest<OtpCubit, OtpState>(
      'a wrong code keeps the challenge so the user can try again',
      build: () {
        when(
          () => repo.verifyCode(challengeId: 'c1', code: '000000'),
        ).thenAnswer((_) async => const Err(Server(code: 'otp_invalid', details: {'attempts_left': 4})));
        return OtpCubit(repo, _challenge);
      },
      act: (c) => c.verify('000000'),
      skip: 1,
      expect: () => [
        OtpState(
          challenge: _challenge,
          failure: const Server(code: 'otp_invalid', details: {'attempts_left': 4}),
        ),
      ],
    );

    blocTest<OtpCubit, OtpState>(
      'resend swaps in the new challenge',
      build: () {
        final next = OtpChallenge(
          id: 'c2',
          phone: _challenge.phone,
          flow: _challenge.flow,
          maskedPhone: _challenge.maskedPhone,
          resendAt: DateTime(2027),
        );
        when(
          () => repo.sendCode(phone: _challenge.phone, flow: _challenge.flow),
        ).thenAnswer((_) async => Ok(next));
        return OtpCubit(repo, _challenge);
      },
      act: (c) => c.resend(),
      skip: 1,
      verify: (c) => expect(c.state.challenge.id, 'c2'),
    );
  });
}
