import 'package:feature_cards/src/domain/entities/payment_card.dart';
import 'package:feature_cards/src/presentation/bloc/cards_bloc.dart';
import 'package:feature_cards/src/presentation/widgets/card_face.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kast_core/kast_core.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

class CardsScreen extends StatelessWidget {
  const CardsScreen({required this.createBloc, super.key});

  final CardsBloc Function() createBloc;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => createBloc()..add(const CardsRequested()), child: const CardsView());
  }
}

class CardsView extends StatelessWidget {
  const CardsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cards')),
      body: BlocConsumer<CardsBloc, CardsState>(
        listenWhen: (prev, next) => next is CardsLoaded && next.error != null,
        listener: (context, state) {
          final failure = (state as CardsLoaded).error!;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_message(failure))));
        },
        builder: (context, state) => switch (state) {
          CardsLoading() => const Center(child: CircularProgressIndicator()),
          CardsFailure(:final failure) => Center(
            child: Padding(
              padding: const EdgeInsets.all(KastSpace.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: KastSpace.lg,
                children: [
                  Text(_message(failure), textAlign: TextAlign.center),
                  KastButton(
                    label: 'Try again',
                    onPressed: () => context.read<CardsBloc>().add(const CardsRequested()),
                  ),
                ],
              ),
            ),
          ),
          CardsLoaded(:final cards) when cards.isEmpty => const Center(child: Text('No cards yet.')),
          CardsLoaded(:final cards, :final busyCardId) => RefreshIndicator(
            onRefresh: () async => context.read<CardsBloc>().add(const CardsRequested()),
            child: ListView.separated(
              padding: const EdgeInsets.all(KastSpace.lg),
              itemCount: cards.length,
              separatorBuilder: (_, _) => const SizedBox(height: KastSpace.xl),
              itemBuilder: (context, i) => _CardItem(card: cards[i], busy: busyCardId == cards[i].id),
            ),
          ),
        },
      ),
    );
  }

  static String _message(Failure failure) => switch (failure) {
    Network() => "Can't reach Kast. Check your connection.",
    _ => failure.message ?? 'Something went wrong.',
  };
}

class _CardItem extends StatelessWidget {
  const _CardItem({required this.card, required this.busy});

  final PaymentCard card;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CardsBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KastSpace.md,
      children: [
        CardFace(card: card),
        Row(
          children: [
            Text(card.label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(width: KastSpace.sm),
            StatusChip(
              card.isFrozen ? 'Frozen' : 'Active',
              tone: card.isFrozen ? StatusTone.warning : StatusTone.success,
            ),
            const Spacer(),
            SizedBox(
              width: 160,
              child: KastButton(
                label: card.isFrozen ? 'Unfreeze' : 'Freeze',
                icon: card.isFrozen ? Icons.lock_open : Icons.ac_unit,
                loading: busy,
                onPressed: () => bloc.add(card.isFrozen ? UnfreezeRequested(card.id) : FreezeRequested(card.id)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
