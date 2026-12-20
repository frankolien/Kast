import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:feature_auth/src/domain/repositories/auth_repository.dart';

sealed class AuthEvent {
  const AuthEvent();
}

final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class DevSignInRequested extends AuthEvent {
  const DevSignInRequested();
}

final class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}

final class _SessionExpired extends AuthEvent {
  const _SessionExpired();
}

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthUnknown extends AuthState {
  const AuthUnknown();
}

final class SignedOut extends AuthState {
  const SignedOut({this.expired = false});

  final bool expired;

  @override
  List<Object?> get props => [expired];
}

final class NeedsKyc extends AuthState {
  const NeedsKyc();
}

final class SignedIn extends AuthState {
  const SignedIn();
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repo) : super(const AuthUnknown()) {
    on<AuthStarted>(_onStarted, transformer: droppable());
    on<DevSignInRequested>(_onDevSignIn, transformer: droppable());
    on<SignOutRequested>(_onSignOut, transformer: droppable());
    on<_SessionExpired>(_onExpired);
    _expirySub = _repo.sessionExpired.listen((_) => add(const _SessionExpired()));
  }

  final AuthRepository _repo;
  late final StreamSubscription<void> _expirySub;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(await _repo.restore() ? const SignedIn() : const SignedOut());
  }

  Future<void> _onDevSignIn(DevSignInRequested event, Emitter<AuthState> emit) async {
    await _repo.signInDev();
    emit(const SignedIn());
  }

  Future<void> _onSignOut(SignOutRequested event, Emitter<AuthState> emit) async {
    await _repo.signOut();
    emit(const SignedOut());
  }

  Future<void> _onExpired(_SessionExpired event, Emitter<AuthState> emit) async {
    await _repo.signOut();
    emit(const SignedOut(expired: true));
  }

  @override
  Future<void> close() async {
    await _expirySub.cancel();
    await super.close();
  }
}
