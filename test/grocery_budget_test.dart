import 'package:flutter_test/flutter_test.dart';
import 'package:kitchen_ai/data/models/models.dart';
import 'package:kitchen_ai/services/grocery_budget.dart';

GroceryItem _item(
  String id,
  double price, {
  bool purchased = false,
  String monthKey = '2026-12',
}) =>
    GroceryItem(
      id: id,
      name: 'Item $id',
      qtyLabel: '',
      estimatedPrice: price,
      isPurchased: purchased,
      monthKey: monthKey,
      updatedAt: '2026-12-27T00:00:00.000Z',
    );

void main() {
  group('calculateBudget', () {
    test('empty list has zero totals', () {
      final summary = calculateBudget(const <GroceryItem>[]);

      expect(summary.budgetTotal, 0);
      expect(summary.purchasedTotal, 0);
      expect(summary.remaining, 0);
      expect(summary.itemCount, 0);
      expect(summary.purchasedCount, 0);
    });

    test('sums budget and purchased items separately', () {
      final summary = calculateBudget([
        _item('1', 4.50, purchased: true),
        _item('2', 2.25),
        _item('3', 3.00, purchased: true),
      ]);

      expect(summary.budgetTotal, 9.75);
      expect(summary.purchasedTotal, 7.50);
      expect(summary.remaining, 2.25);
      expect(summary.itemCount, 3);
      expect(summary.purchasedCount, 2);
    });

    test('rounds floating point drift to two decimals', () {
      final summary = calculateBudget([
        _item('1', 0.10),
        _item('2', 0.20, purchased: true),
      ]);

      expect(summary.budgetTotal, 0.30);
      expect(summary.purchasedTotal, 0.20);
      expect(summary.remaining, 0.10);
    });

    test('clamps negative prices to zero', () {
      final summary = calculateBudget([_item('1', -5)]);
      expect(summary.budgetTotal, 0);
      expect(summary.purchasedTotal, 0);
    });
  });

  test('formatMoney renders two decimal places', () {
    expect(formatMoney(9.5), '\$9.50');
    expect(formatMoney(12), '\$12.00');
  });
}
