import 'package:bloc_test/bloc_test.dart';
import 'package:feature_home/feature_home.dart';
import 'package:feature_home/src/domain/usecases/get_accounts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kast_core/kast_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements AccountsRepository {}

const _spend = Account(id: 'a1', type: AccountType.spend, available: Money.usd(1250000000));
const _reserve = Account(id: 'a2', type: AccountType.reserve, available: Money.usd(500000000), apyBps: 800);

void main() {
  late _MockRepo repo;

  setUp(() => repo = _MockRepo());

  blocTest<HomeCubit, HomeState>(
    'no cache: loading, then loaded, Spend sorted first',
    build: () {
      when(() => repo.cached()).thenAnswer((_) async => null);
      when(() => repo.fetch()).thenAnswer((_) async => const Ok([_reserve, _spend]));
      return HomeCubit(GetAccounts(repo));
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const HomeLoaded([_spend, _reserve]),
    ],
  );

  blocTest<HomeCubit, HomeState>(
    'cache shows first, a failed refresh keeps it and flags it stale',
    build: () {
      when(() => repo.cached()).thenAnswer((_) async => [_spend]);
      when(() => repo.fetch()).thenAnswer((_) async => const Err(Network()));
      return HomeCubit(GetAccounts(repo));
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const HomeLoaded([_spend], refreshing: true),
      const HomeLoaded([_spend], staleBecause: Network()),
    ],
  );

  blocTest<HomeCubit, HomeState>(
    'no cache and no network is a failure',
    build: () {
      when(() => repo.cached()).thenAnswer((_) async => null);
      when(() => repo.fetch()).thenAnswer((_) async => const Err(Network()));
      return HomeCubit(GetAccounts(repo));
    },
    act: (cubit) => cubit.load(),
    expect: () => [const HomeFailure(Network())],
  );

  test('total adds every account', () {
    expect(const HomeLoaded([_spend, _reserve]).total, const Money.usd(1750000000));
  });
}
