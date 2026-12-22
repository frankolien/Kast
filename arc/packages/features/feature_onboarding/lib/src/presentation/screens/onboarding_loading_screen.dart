import 'package:feature_onboarding/src/presentation/bloc/onboarding_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

class OnboardingLoadingScreen extends StatelessWidget {
  const OnboardingLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<OnboardingCubit>().state;

    return Scaffold(
      body: Center(
        child: state.failure == null
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.all(KastSpace.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: KastSpace.lg,
                  children: [
                    const StatusChip("Couldn't load your account.", tone: StatusTone.warning),
                    KastButton(label: 'Try again', onPressed: () => context.read<OnboardingCubit>().load()),
                  ],
                ),
              ),
      ),
    );
  }
}
