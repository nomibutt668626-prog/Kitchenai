import 'package:flutter/material.dart';

import '../widgets/cards.dart';

class AiScanScreen extends StatelessWidget {
  const AiScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle(title: 'AI Scan'),
        BigCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.document_scanner_outlined,
                size: 52,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 14),
              Text(
                'AI Photo Calorie & Ingredient Scanner — Coming in Phase 2',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Point your camera at a meal to estimate calories, macros, and '
                'ingredients right on your phone. This feature is not active yet; '
                'no photos leave your device and no API keys are configured.',
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
        const SectionTitle(title: 'Sample Preview (Mock Data)'),
        BigCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Homemade Veggie Omelette',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '245 kcal',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _MacroTile(label: 'Protein', value: '16 g'),
                  ),
                  Expanded(
                    child: _MacroTile(label: 'Carbs', value: '9 g'),
                  ),
                  Expanded(
                    child: _MacroTile(label: 'Fat', value: '16 g'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Ingredients',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text('Eggs, spinach, tomato, onion, a little cheese'),
              const SizedBox(height: 12),
              Text(
                'Benefits',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'High in protein with leafy greens for iron and fiber; '
                'a filling, low-sugar meal.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MacroTile extends StatelessWidget {
  const _MacroTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
