import 'dart:async';

import 'package:feature_auth/src/domain/entities/otp_challenge.dart';
import 'package:feature_auth/src/presentation/bloc/otp_cubit.dart';
import 'package:feature_auth/src/presentation/widgets/auth_failure_message.dart';
import 'package:feature_auth/src/presentation/widgets/auth_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({
    required this.challenge,
    required this.createCubit,
    required this.onVerified,
    required this.onBack,
    super.key,
  });

  final OtpChallenge challenge;
  final OtpCubit Function(OtpChallenge) createCubit;
  final VoidCallback onVerified;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => createCubit(challenge),
    child: BlocListener<OtpCubit, OtpState>(
      listenWhen: (a, b) => b.verified && !a.verified,
      listener: (_, _) => onVerified(),
      child: _OtpView(onBack: onBack),
    ),
  );
}

class _OtpView extends StatefulWidget {
  const _OtpView({required this.onBack});

  final VoidCallback onBack;

  @override
  State<_OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<_OtpView> {
  final _code = TextEditingController();
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OtpCubit>();
    final state = context.watch<OtpCubit>().state;
    final text = Theme.of(context).textTheme;
    final colors = context.kastColors;
    final wait = state.challenge.resendAt.difference(DateTime.now()).inSeconds;

    return BlocListener<OtpCubit, OtpState>(
      listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
      listener: (_, _) => _code.clear(),
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: KastSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthHeader(onBack: widget.onBack),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: KastSpace.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: KastSpace.xxl * 2),
                      const KastIcon(KastIcons.shieldVerify, size: 48),
                      const SizedBox(height: KastSpace.xl),
                      Text('Enter the code', style: text.headlineSmall?.copyWith(fontSize: 24, fontWeight: FontWeight.w500)),
                      const SizedBox(height: KastSpace.sm),
                      Text(
                        'We sent a 6-digit code to ${state.challenge.maskedPhone}.',
                        style: text.bodyMedium?.copyWith(color: colors.muted),
                      ),
                      const SizedBox(height: KastSpace.xxl),
                      KastCodeField(
                        controller: _code,
                        enabled: !state.busy,
                        hasError: state.failure != null,
                        onCompleted: cubit.verify,
                      ),
                      const SizedBox(height: KastSpace.md),
                      if (state.failure != null)
                        Text(
                          authFailureMessage(state.failure!),
                          key: const Key('otp-error'),
                          style: text.bodySmall?.copyWith(color: colors.danger),
                        ),
                      const SizedBox(height: KastSpace.sm),
                      Row(
                        children: [
                          if (wait > 0)
                            Text(
                              'Resend code in 0:${wait.toString().padLeft(2, '0')}',
                              style: text.bodyMedium?.copyWith(color: colors.muted),
                            )
                          else
                            TextButton(
                              onPressed: state.busy ? null : cubit.resend,
                              style: TextButton.styleFrom(padding: EdgeInsets.zero),
                              child: const Text('Resend code'),
                            ),
                          const Spacer(),
                          if (state.busy) const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                        ],
                      ),
                      if (state.challenge.devCode case final devCode?) ...[
                        const SizedBox(height: KastSpace.xl),
                        KastTag('Dev code $devCode', key: const Key('dev-code')),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
