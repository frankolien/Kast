import 'package:feature_auth/src/domain/entities/country.dart';
import 'package:feature_auth/src/domain/entities/otp_challenge.dart';
import 'package:feature_auth/src/domain/repositories/auth_repository.dart';
import 'package:feature_auth/src/presentation/bloc/phone_cubit.dart';
import 'package:feature_auth/src/presentation/widgets/auth_failure_message.dart';
import 'package:feature_auth/src/presentation/widgets/auth_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

class PhoneScreen extends StatelessWidget {
  const PhoneScreen({required this.createCubit, required this.onCodeSent, required this.onBack, super.key});

  final PhoneCubit Function() createCubit;
  final ValueChanged<OtpChallenge> onCodeSent;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => createCubit(),
    child: BlocListener<PhoneCubit, PhoneState>(
      listenWhen: (a, b) => b.sent != null && a.sent != b.sent,
      listener: (_, state) => onCodeSent(state.sent!),
      child: _PhoneView(onBack: onBack),
    ),
  );
}

class _PhoneView extends StatelessWidget {
  const _PhoneView({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PhoneCubit>();
    final state = context.watch<PhoneCubit>().state;
    final colors = context.kastColors;
    final title = cubit.flow == PhoneFlow.signUp ? 'Sign up' : 'Log in';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: KastSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthHeader(onBack: onBack),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: KastSpace.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: KastSpace.xxl * 2),
                    const KastLogo.mark(height: 88, color: Color(0xFFA3A3A3)),
                    const SizedBox(height: KastSpace.lg),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: KastSpace.xxl + KastSpace.sm),
                    _PhoneField(state: state),
                    if (state.failure != null) ...[
                      const SizedBox(height: KastSpace.md),
                      Text(
                        authFailureMessage(state.failure!),
                        key: const Key('phone-error'),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.danger),
                      ),
                    ],
                    const SizedBox(height: KastSpace.xxl + KastSpace.sm),
                    KastButton(
                      label: 'Continue',
                      loading: state.busy,
                      onPressed: state.canSubmit ? cubit.submit : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhoneField extends StatelessWidget {
  const _PhoneField({required this.state});

  final PhoneState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PhoneCubit>();
    final colors = context.kastColors;
    final text = Theme.of(context).textTheme;

    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: KastSpace.lg),
      decoration: BoxDecoration(
        color: colors.tile,
        borderRadius: BorderRadius.circular(KastRadius.card),
        border: Border.all(color: state.failure != null ? colors.danger : Colors.transparent),
      ),
      child: Row(
        children: [
          InkWell(
            key: const Key('country-picker'),
            borderRadius: BorderRadius.circular(KastRadius.tile),
            onTap: () async {
              final picked = await _pickCountry(context, state.country);
              if (picked != null) cubit.countryChanged(picked);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: KastSpace.sm),
              child: Row(
                spacing: KastSpace.sm,
                children: [
                  Text('+${state.country.dialCode}', style: text.bodyLarge),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 26),
                ],
              ),
            ),
          ),
          const SizedBox(width: KastSpace.lg),
          Expanded(
            child: TextField(
              key: const Key('phone-input'),
              autofocus: true,
              enabled: !state.busy,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9 ]')), LengthLimitingTextInputFormatter(16)],
              style: text.bodyLarge,
              onChanged: cubit.numberChanged,
              onSubmitted: (_) => cubit.submit(),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Enter mobile number',
                hintStyle: text.bodyLarge?.copyWith(color: colors.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Future<Country?> _pickCountry(BuildContext context, Country current) => showModalBottomSheet<Country>(
    context: context,
    backgroundColor: context.kastColors.tile,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final c in Country.all)
            ListTile(
              leading: Text(c.flag, style: const TextStyle(fontSize: 24)),
              title: Text(c.name),
              trailing: Text('+${c.dialCode}', style: TextStyle(color: sheet.kastColors.muted)),
              selected: c == current,
              onTap: () => Navigator.of(sheet).pop(c),
            ),
        ],
      ),
    ),
  );
}
