import 'package:flutter/material.dart';

import '../services/recipe_matcher.dart';
import '../state/app_state.dart';
import '../widgets/cards.dart';

const List<String> _fridgeCategories = <String>[
  'Produce',
  'Dairy',
  'Pantry',
  'Protein',
  'Other',
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});

  final AppState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  String _category = 'Produce';
  bool _readyOnly = false;
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _addFridgeItem() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    await widget.state.addFridgeItem(
      name: name,
      category: _category,
      quantity: _quantityController.text,
    );
    _nameController.clear();
    _quantityController.clear();
    if (mounted) FocusScope.of(context).unfocus();
  }

  Future<void> _addMissing(RecipeMatch match) async {
    final added = await widget.state.addMissingToGrocery(match.missing);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added == 0
              ? 'Already on your grocery list'
              : 'Added $added item${added == 1 ? '' : 's'} to Grocery',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final state = widget.state;
        final theme = Theme.of(context);
        final matches = matchRecipes(
          state.recipes,
          state.fridgeItems.map((item) => item.name),
        );
        final visible = matches
            .where(
              (match) =>
                  (!_readyOnly || match.missingCount == 0) &&
                  (!_favoritesOnly || match.recipe.isFavorite),
            )
            .toList(growable: false);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionTitle(title: 'My Fridge'),
            BigCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.fridgeItems.isEmpty)
                    Text(
                      'Add what is in your fridge to see recipes you can cook.',
                      style: theme.textTheme.bodyLarge,
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final item in state.fridgeItems)
                          InputChip(
                            label: Text(
                              item.quantity.isEmpty
                                  ? item.name
                                  : '${item.name} (${item.quantity})',
                            ),
                            onDeleted: () =>
                                state.removeFridgeItem(item.id),
                          ),
                      ],
                    ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _nameController,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addFridgeItem(),
                    decoration: const InputDecoration(
                      labelText: 'Ingredient name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _category,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            for (final category in _fridgeCategories)
                              DropdownMenuItem<String>(
                                value: category,
                                child: Text(category),
                              ),
                          ],
                          onChanged: (value) =>
                              setState(() => _category = value ?? 'Other'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _quantityController,
                          decoration: const InputDecoration(
                            labelText: 'Qty (optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _addFridgeItem,
                      icon: const Icon(Icons.add),
                      label: const Text('Add to Fridge'),
                    ),
                  ),
                ],
              ),
            ),
            SectionTitle(
              title: 'Fridge-to-Recipe',
              trailing: Text(
                '${visible.length} recipes',
                style: theme.textTheme.bodyMedium,
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('Ready to cook'),
                  selected: _readyOnly,
                  onSelected: (value) => setState(() => _readyOnly = value),
                ),
                FilterChip(
                  label: const Text('Favorites'),
                  selected: _favoritesOnly,
                  onSelected: (value) =>
                      setState(() => _favoritesOnly = value),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (visible.isEmpty)
              const EmptyState(
                icon: Icons.search_off,
                message: 'No recipes match these filters yet.',
              )
            else
              for (final match in visible) ...[
                _RecipeCard(
                  match: match,
                  onFavorite: () =>
                      state.toggleRecipeFavorite(match.recipe.id),
                  onAddMissing: () => _addMissing(match),
                ),
                const SizedBox(height: 12),
              ],
          ],
        );
      },
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.match,
    required this.onFavorite,
    required this.onAddMissing,
  });

  final RecipeMatch match;
  final VoidCallback onFavorite;
  final VoidCallback onAddMissing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recipe = match.recipe;
    final missingLabel = match.missingCount == 1
        ? '1 missing ingredient'
        : '${match.missingCount} missing ingredients';

    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  recipe.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: recipe.isFavorite ? 'Remove favorite' : 'Favorite',
                onPressed: onFavorite,
                icon: Icon(
                  recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: recipe.isFavorite ? theme.colorScheme.error : null,
                ),
              ),
            ],
          ),
          Text(
            '${recipe.category}  •  ${recipe.prepMinutes} min  •  $missingLabel',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (recipe.healthNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              recipe.healthNote,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final ingredient in match.matched)
                Chip(
                  label: Text('✓ $ingredient'),
                  backgroundColor: theme.colorScheme.primaryContainer,
                ),
              for (final ingredient in match.missing)
                Chip(
                  label: Text('+ $ingredient'),
                  backgroundColor: theme.colorScheme.secondaryContainer,
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (match.missing.isNotEmpty)
            FilledButton.icon(
              onPressed: onAddMissing,
              icon: const Icon(Icons.add_shopping_cart),
              label: Text('Add ${match.missingCount} missing to Grocery'),
            )
          else
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                const Text('You have everything for this recipe!'),
              ],
            ),
          const SizedBox(height: 6),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            title: Text(
              'Steps (${recipe.steps.length})',
              style: theme.textTheme.titleMedium,
            ),
            children: [
              for (var i = 0; i < recipe.steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${i + 1}. '),
                      Expanded(child: Text(recipe.steps[i])),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
