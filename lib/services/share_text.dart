import '../data/models/models.dart';
import 'grocery_budget.dart';

/// Formats a grocery list as plain text suitable for pasting into WhatsApp.
String formatGroceryShareText(Iterable<GroceryItem> items, String monthKey) {
  final list = items.toList(growable: false);
  final summary = calculateBudget(list);
  final buffer = StringBuffer('*KitchenAI Grocery List ($monthKey)*\n\n');

  if (list.isEmpty) {
    buffer.writeln('No items yet.');
  }
  for (final item in list) {
    final mark = item.isPurchased ? '\u2705' : '\u2B1C';
    final qty =
        item.qtyLabel.trim().isEmpty ? '' : ' (${item.qtyLabel.trim()})';
    final price = item.estimatedPrice > 0
        ? ' - ${formatMoney(item.estimatedPrice)}'
        : '';
    buffer.writeln('$mark ${item.name}$qty$price');
  }

  buffer
    ..writeln()
    ..writeln('*Budget:* ${formatMoney(summary.budgetTotal)}')
    ..writeln('*Purchased:* ${formatMoney(summary.purchasedTotal)}')
    ..writeln('*Remaining:* ${formatMoney(summary.remaining)}');
  return buffer.toString().trimRight();
}
