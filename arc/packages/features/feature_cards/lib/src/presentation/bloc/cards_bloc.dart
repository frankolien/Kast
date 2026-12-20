import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:feature_cards/src/domain/entities/payment_card.dart';
import 'package:feature_cards/src/domain/usecases/card_usecases.dart';
import 'package:kast_core/kast_core.dart';

sealed class CardsEvent {
  const CardsEvent();
}

final class CardsRequested extends CardsEvent {
  const CardsRequested();
}

final class FreezeRequested extends CardsEvent {
  const FreezeRequested(this.cardId);
  final String cardId;
}

final class UnfreezeRequested extends CardsEvent {
  const UnfreezeRequested(this.cardId);
  final String cardId;
}

sealed class CardsState extends Equatable {
  const CardsState();

  @override
  List<Object?> get props => [];
}

final class CardsLoading extends CardsState {
  const CardsLoading();
}

final class CardsLoaded extends CardsState {
  const CardsLoaded(this.cards, {this.busyCardId, this.error});

  final List<PaymentCard> cards;

  final String? busyCardId;

  final Failure? error;

  CardsLoaded copyWith({List<PaymentCard>? cards, String? busyCardId, Failure? error}) =>
      CardsLoaded(cards ?? this.cards, busyCardId: busyCardId, error: error);

  @override
  List<Object?> get props => [cards, busyCardId, error];
}

final class CardsFailure extends CardsState {
  const CardsFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

class CardsBloc extends Bloc<CardsEvent, CardsState> {
  CardsBloc(this._getCards, this._freeze, this._unfreeze) : super(const CardsLoading()) {
    on<CardsRequested>(_onRequested, transformer: restartable());
    on<FreezeRequested>((e, emit) => _change(e.cardId, _freeze.call, emit), transformer: droppable());
    on<UnfreezeRequested>((e, emit) => _change(e.cardId, _unfreeze.call, emit), transformer: droppable());
  }

  final GetCards _getCards;
  final FreezeCard _freeze;
  final UnfreezeCard _unfreeze;

  Future<void> _onRequested(CardsRequested event, Emitter<CardsState> emit) async {
    if (state is! CardsLoaded) {
      final cached = await _getCards.cached();
      if (cached != null) emit(CardsLoaded(cached));
    }
    final result = await _getCards();
    final current = state;
    switch (result) {
      case Ok(:final value):
        emit(CardsLoaded(value));
      case Err(:final failure):
        emit(current is CardsLoaded ? current.copyWith(error: failure) : CardsFailure(failure));
    }
  }

  Future<void> _change(
    String cardId,
    Future<Result<PaymentCard>> Function(String id) action,
    Emitter<CardsState> emit,
  ) async {
    final current = state;
    if (current is! CardsLoaded) return;
    emit(current.copyWith(busyCardId: cardId));

    switch (await action(cardId)) {
      case Ok(value: final updated):
        emit(
          CardsLoaded([
            for (final c in current.cards)
              if (c.id == updated.id) updated else c,
          ]),
        );
      case Err(:final failure):
        emit(current.copyWith(error: failure));
    }
  }
}
