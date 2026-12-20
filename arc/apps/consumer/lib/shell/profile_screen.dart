import 'package:feature_auth/feature_auth.dart';
import 'package:feature_home/feature_home.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kast_consumer/env.dart';
import 'package:kast_local_store/kast_local_store.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.visibility, super.key});

  final BalanceVisibilityCubit visibility;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        children: [
          BlocBuilder<BalanceVisibilityCubit, bool>(
            bloc: visibility,
            builder: (context, visible) => SwitchListTile(
              title: const Text('Show balance'),
              subtitle: const Text('Remembered across restarts (hydrated_bloc)'),
              value: visible,
              onChanged: (_) => visibility.toggle(),
            ),
          ),
          const ListTile(
            leading: Icon(Icons.key_outlined),
            title: Text('Passkeys'),
            subtitle: Text('Season 3'),
            enabled: false,
          ),
          const ListTile(
            leading: Icon(Icons.verified_user_outlined),
            title: Text('Account status'),
            subtitle: Text('Season 3'),
            enabled: false,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () async {
              final auth = context.read<AuthBloc>();
              await LocalStore.clear();
              auth.add(const SignOutRequested());
            },
          ),
          const ListTile(dense: true, title: Text('API: ${Env.apiUrl}'), subtitle: Text('Version ${Env.appVersion}')),
        ],
      ),
    );
  }
}
