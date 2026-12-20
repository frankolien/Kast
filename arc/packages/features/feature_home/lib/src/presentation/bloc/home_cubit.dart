import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:feature_home/src/domain/entities/account.dart';
import 'package:feature_home/src/domain/usecases/get_accounts.dart';
import 'package:kast_core/kast_core.dart';

sealed class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

final class HomeLoading extends HomeState {
  const HomeLoading();
}

final class HomeLoaded extends HomeState {
  const HomeLoaded(this.accounts, {this.refreshing = false, this.staleBecause});

  final List<Account> accounts;
  final bool refreshing;
  final Failure? staleBecause;

  Money get total => accounts.map((a) => a.available).fold(const Money.usd(0), (sum, m) => sum + m);

  @override
  List<Object?> get props => [accounts, refreshing, staleBecause];
}

final class HomeFailure extends HomeState {
  const HomeFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._getAccounts) : super(const HomeLoading());

  final GetAccounts _getAccounts;

  Future<void> load() async {
    final cached = await _getAccounts.cached();
    if (cached != null && state is! HomeLoaded) emit(HomeLoaded(cached, refreshing: true));
    await refresh();
  }

  Future<void> refresh() async {
    final current = state;
    if (current is HomeLoaded) emit(HomeLoaded(current.accounts, refreshing: true));

    final result = await _getAccounts();
    switch (result) {
      case Ok(:final value):
        emit(HomeLoaded(value));
      case Err(:final failure):
        emit(current is HomeLoaded ? HomeLoaded(current.accounts, staleBecause: failure) : HomeFailure(failure));
    }
  }
}
