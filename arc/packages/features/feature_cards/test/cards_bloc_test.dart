import 'package:bloc_test/bloc_test.dart';
import 'package:feature_cards/feature_cards.dart';
import 'package:feature_cards/src/domain/usecases/card_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kast_core/kast_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements CardsRepository {}

const _active = PaymentCard(
  id: 'c1',
  kind: CardKind.virtual,
  status: CardStatus.active,
  last4: '4821',
  label: 'Everyday',
  network: 'visa',
  expiry: '11/29',
);
final _frozen = PaymentCard(
  id: _active.id,
  kind: _active.kind,
  status: CardStatus.frozen,
  last4: _active.last4,
  label: _active.label,
  network: _active.network,
  expiry: _active.expiry,
);

void main() {
  late _MockRepo repo;

  CardsBloc build() => CardsBloc(GetCards(repo), FreezeCard(repo), UnfreezeCard(repo));

  setUp(() {
    repo = _MockRepo();
    when(() => repo.cached()).thenAnswer((_) async => null);
  });

  blocTest<CardsBloc, CardsState>(
    'loads cards',
    setUp: () => when(() => repo.getCards()).thenAnswer((_) async => const Ok([_active])),
    build: build,
    act: (bloc) => bloc.add(const CardsRequested()),
    expect: () => [
      const CardsLoaded([_active]),
    ],
  );

  blocTest<CardsBloc, CardsState>(
    'freeze: busy, then the frozen card',
    setUp: () => when(() => repo.freeze('c1')).thenAnswer((_) async => Ok(_frozen)),
    build: build,
    seed: () => const CardsLoaded([_active]),
    act: (bloc) => bloc.add(const FreezeRequested('c1')),
    expect: () => [
      const CardsLoaded([_active], busyCardId: 'c1'),
      CardsLoaded([_frozen]),
    ],
  );

  blocTest<CardsBloc, CardsState>(
    'double tap on Freeze sends one request (droppable)',
    setUp: () => when(() => repo.freeze('c1')).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return Ok(_frozen);
    }),
    build: build,
    seed: () => const CardsLoaded([_active]),
    act: (bloc) => bloc
      ..add(const FreezeRequested('c1'))
      ..add(const FreezeRequested('c1')),
    wait: const Duration(milliseconds: 50),
    verify: (_) => verify(() => repo.freeze('c1')).called(1),
  );

  blocTest<CardsBloc, CardsState>(
    'a failed freeze keeps the card and reports the error',
    setUp: () => when(() => repo.freeze('c1')).thenAnswer((_) async => const Err(Network())),
    build: build,
    seed: () => const CardsLoaded([_active]),
    act: (bloc) => bloc.add(const FreezeRequested('c1')),
    expect: () => [
      const CardsLoaded([_active], busyCardId: 'c1'),
      const CardsLoaded([_active], error: Network()),
    ],
  );
}
