import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:feature_auth/src/domain/repositories/auth_repository.dart';
import 'package:kast_core/kast_core.dart';

sealed class AuthEvent {
  const AuthEvent();
}

final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class DevSessionRequested extends AuthEvent {
  const DevSessionRequested(this.kind);

  final DevSessionKind kind;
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
  const SignedOut({this.expired = false, this.busy, this.failure});

  final bool expired;
  final DevSessionKind? busy;
  final Failure? failure;

  @override
  List<Object?> get props => [expired, busy, failure];
}

final class SignedIn extends AuthState {
  const SignedIn();
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repo) : super(const AuthUnknown()) {
    on<AuthStarted>(_onStarted, transformer: droppable());
    on<DevSessionRequested>(_onDevSession, transformer: droppable());
    on<SignOutRequested>(_onSignOut, transformer: droppable());
    on<_SessionExpired>(_onExpired);
    _expirySub = _repo.sessionExpired.listen((_) => add(const _SessionExpired()));
  }

  final AuthRepository _repo;
  late final StreamSubscription<void> _expirySub;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(await _repo.restore() ? const SignedIn() : const SignedOut());
  }

  Future<void> _onDevSession(DevSessionRequested event, Emitter<AuthState> emit) async {
    emit(SignedOut(busy: event.kind));
    switch (await _repo.startDevSession(event.kind)) {
      case Ok():
        emit(const SignedIn());
      case Err(:final failure):
        emit(SignedOut(failure: failure));
    }
  }

  Future<void> _onSignOut(SignOutRequested event, Emitter<AuthState> emit) async {
    await _repo.signOut();
    emit(const SignedOut());
  }

  Future<void> _onExpired(_SessionExpired event, Emitter<AuthState> emit) async {
    if (state is SignedOut) return;
    await _repo.signOut();
    emit(const SignedOut(expired: true));
  }

  @override
  Future<void> close() async {
    await _expirySub.cancel();
    await super.close();
  }
}
