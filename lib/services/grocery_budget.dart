import '../data/models/models.dart';

double roundMoney(double value) => (value * 100).roundToDouble() / 100;

String formatMoney(double amount) =>
    '\$${roundMoney(amount).toStringAsFixed(2)}';

class BudgetSummary {
  const BudgetSummary({
    required this.budgetTotal,
    required this.purchasedTotal,
    required this.itemCount,
    required this.purchasedCount,
  });

  final double budgetTotal;
  final double purchasedTotal;
  final int itemCount;
  final int purchasedCount;

  double get remaining => roundMoney(budgetTotal - purchasedTotal);
}

/// Calculates budget, purchased total, and remaining balance for a grocery list.
BudgetSummary calculateBudget(Iterable<GroceryItem> items) {
  var budget = 0.0;
  var purchased = 0.0;
  var itemCount = 0;
  var purchasedCount = 0;

  for (final item in items) {
    final price = item.estimatedPrice < 0 ? 0.0 : item.estimatedPrice;
    budget += price;
    itemCount++;
    if (item.isPurchased) {
      purchased += price;
      purchasedCount++;
    }
  }

  return BudgetSummary(
    budgetTotal: roundMoney(budget),
    purchasedTotal: roundMoney(purchased),
    itemCount: itemCount,
    purchasedCount: purchasedCount,
  );
}
