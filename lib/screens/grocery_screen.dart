import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../services/grocery_budget.dart';
import '../services/share_text.dart';
import '../state/app_state.dart';
import '../widgets/cards.dart';

class GroceryScreen extends StatefulWidget {
  const GroceryScreen({super.key, required this.state});

  final AppState state;

  @override
  State<GroceryScreen> createState() => _GroceryScreenState();
}

class _GroceryScreenState extends State<GroceryScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _qtyController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _addItem() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    final price =
        double.tryParse(_priceController.text.trim().replaceAll(',', '.')) ?? 0;
    await widget.state.addGroceryItem(
      name: name,
      qtyLabel: _qtyController.text,
      estimatedPrice: price,
    );
    _nameController.clear();
    _qtyController.clear();
    _priceController.clear();
    if (mounted) FocusScope.of(context).unfocus();
  }

  Future<void> _shareList() async {
    final state = widget.state;
    final text =
        formatGroceryShareText(state.groceryItems, state.monthKey);
    await Share.share(text, subject: 'KitchenAI Grocery List');
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final state = widget.state;
        final theme = Theme.of(context);
        final budget = state.budget;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SectionTitle(
              title: 'Grocery & Budget',
              trailing: FilledButton.tonalIcon(
                onPressed: _shareList,
                icon: const Icon(Icons.share),
                label: const Text('Share List'),
              ),
            ),
            Text(
              'Month ${state.monthKey}',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            BigCard(
              child: Row(
                children: [
                  Expanded(
                    child: _BudgetStat(
                      label: 'Budget',
                      value: formatMoney(budget.budgetTotal),
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  Expanded(
                    child: _BudgetStat(
                      label: 'Purchased',
                      value: formatMoney(budget.purchasedTotal),
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  Expanded(
                    child: _BudgetStat(
                      label: 'Remaining',
                      value: formatMoney(budget.remaining),
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${budget.purchasedCount} of ${budget.itemCount} items purchased',
              style: theme.textTheme.bodyMedium,
            ),
            const SectionTitle(title: 'Add Item'),
            BigCard(
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Item name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _qtyController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Qty (optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _priceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _addItem(),
                          decoration: const InputDecoration(
                            labelText: 'Est. price',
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
                      onPressed: _addItem,
                      icon: const Icon(Icons.add),
                      label: const Text('Add to List'),
                    ),
                  ),
                ],
              ),
            ),
            const SectionTitle(title: 'This Month'),
            if (state.groceryItems.isEmpty)
              const EmptyState(
                icon: Icons.shopping_basket_outlined,
                message: 'Your grocery list is empty. Add an item above.',
              )
            else
              for (final item in state.groceryItems) ...[
                BigCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: ListTile(
                    leading: Checkbox(
                      value: item.isPurchased,
                      onChanged: (value) => state.setGroceryPurchased(
                        item.id,
                        value ?? false,
                      ),
                    ),
                    title: Text(
                      item.qtyLabel.isEmpty
                          ? item.name
                          : '${item.name} (${item.qtyLabel})',
                      style: item.isPurchased
                          ? const TextStyle(decoration: TextDecoration.lineThrough)
                          : theme.textTheme.titleMedium,
                    ),
                    subtitle: item.estimatedPrice > 0
                        ? Text(formatMoney(item.estimatedPrice))
                        : null,
                    trailing: IconButton(
                      tooltip: 'Remove item',
                      onPressed: () => state.removeGroceryItem(item.id),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
          ],
        );
      },
    );
  }
}

class _BudgetStat extends StatelessWidget {
  const _BudgetStat({
    required this.label,
    required this.value,
    required this.style,
  });

  final String label;
  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          child: Text(
            value,
            style: style?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
