import 'package:feature_onboarding/src/domain/entities/onboarding_step.dart';
import 'package:feature_onboarding/src/presentation/bloc/onboarding_cubit.dart';
import 'package:feature_onboarding/src/presentation/widgets/onboarding_step_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

class OnboardingStepScreen extends StatelessWidget {
  const OnboardingStepScreen({required this.step, super.key});

  final OnboardingStep step;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<OnboardingCubit>().state;
    final cubit = context.read<OnboardingCubit>();
    final copy = _copy[step]!;

    return OnboardingStepScaffold(
      icon: copy.icon,
      title: copy.title,
      subtitle: copy.subtitle,
      primaryLabel: copy.primary,
      busy: state.busy,
      failure: state.failure,
      onPrimary: () => cubit.complete(step),
      onSkip: copy.showSkip ? () => cubit.skip(step) : null,
    );
  }
}

typedef _Copy = ({KastIcons icon, String title, String subtitle, String primary, bool showSkip});

const Map<OnboardingStep, _Copy> _copy = {
  OnboardingStep.biometrics: (
    icon: KastIcons.faceId,
    title: 'Enable Face ID / Touch ID',
    subtitle: 'Quickly and securely access your account without needing to enter your password every time.',
    primary: 'Enable',
    showSkip: true,
  ),
  OnboardingStep.kastTag: (
    icon: KastIcons.usersSingle,
    title: 'Claim your KAST Tag',
    subtitle: 'Create your KAST Tag so friends can find you and send you money.',
    primary: 'Next',
    showSkip: true,
  ),
  OnboardingStep.contacts: (
    icon: KastIcons.contacts,
    title: 'Find your friends on KAST',
    subtitle:
        'Find your friends on KAST, send them money effortlessly, and let them pay you back just as easily.\n\n'
        "We'll only check which of your friends are on KAST. No contact data is stored on our servers.",
    primary: 'Continue',
    showSkip: false,
  ),
  OnboardingStep.terms: (
    icon: KastIcons.file,
    title: 'Terms and Conditions',
    subtitle: 'Review the agreements that come with your KAST account and card.',
    primary: 'Accept all and continue',
    showSkip: false,
  ),
  OnboardingStep.kyc: (
    icon: KastIcons.identify,
    title: 'Verify your identity',
    subtitle: 'Take a photo of your ID and a quick selfie. It takes about two minutes.',
    primary: 'Start verification',
    showSkip: false,
  ),
  OnboardingStep.kycReview: (
    icon: KastIcons.shieldVerify,
    title: 'Verification status',
    subtitle: "We're checking your documents. This usually takes a few minutes.",
    primary: 'Continue',
    showSkip: false,
  ),
  OnboardingStep.done: (
    icon: KastIcons.check,
    title: "You're all set",
    subtitle: '',
    primary: 'Continue',
    showSkip: false,
  ),
};
