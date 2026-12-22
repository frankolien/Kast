import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements AuthRepository {}

void main() {
  late _MockRepo repo;
  late StreamController<void> expired;

  setUp(() {
    repo = _MockRepo();
    expired = StreamController<void>.broadcast();
    when(() => repo.sessionExpired).thenAnswer((_) => expired.stream);
    when(() => repo.signOut()).thenAnswer((_) async {});
  });

  tearDown(() => expired.close());

  blocTest<AuthBloc, AuthState>(
    'restores a saved session',
    build: () {
      when(() => repo.restore()).thenAnswer((_) async => true);
      return AuthBloc(repo);
    },
    act: (bloc) => bloc.add(const AuthStarted()),
    expect: () => [const SignedIn()],
  );

  blocTest<AuthBloc, AuthState>(
    'no saved session means signed out',
    build: () {
      when(() => repo.restore()).thenAnswer((_) async => false);
      return AuthBloc(repo);
    },
    act: (bloc) => bloc.add(const AuthStarted()),
    expect: () => [const SignedOut()],
  );

  blocTest<AuthBloc, AuthState>(
    'a verified code starts the session',
    build: () => AuthBloc(repo),
    seed: () => const SignedOut(),
    act: (bloc) => bloc.add(const SessionStarted()),
    expect: () => [const SignedIn()],
  );

  blocTest<AuthBloc, AuthState>(
    'sign out',
    build: () => AuthBloc(repo),
    seed: () => const SignedIn(),
    act: (bloc) => bloc.add(const SignOutRequested()),
    expect: () => [const SignedOut()],
  );

  blocTest<AuthBloc, AuthState>(
    'an expired session signs out and says why',
    build: () => AuthBloc(repo),
    seed: () => const SignedIn(),
    act: (_) => expired.add(null),
    expect: () => [const SignedOut(expired: true)],
    verify: (_) => verify(() => repo.signOut()).called(1),
  );
}
