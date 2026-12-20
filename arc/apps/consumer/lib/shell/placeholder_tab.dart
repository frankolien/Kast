import 'package:flutter/material.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

class PlaceholderTab extends StatelessWidget {
  const PlaceholderTab({required this.title, required this.season, super.key});

  final String title;
  final String season;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(KastSpace.screen, KastSpace.lg, KastSpace.screen, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.headlineMedium),
              const SizedBox(height: KastSpace.xl),
              KastCard(
                child: SizedBox(
                  width: double.infinity,
                  child: Text('Built in $season.', style: text.bodyLarge?.copyWith(color: context.kastColors.muted)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
