import 'package:flutter_test/flutter_test.dart';
import 'package:kitchen_ai/data/models/models.dart';
import 'package:kitchen_ai/services/share_text.dart';

void main() {
  test('formatGroceryShareText includes totals and checkmarks', () {
    final text = formatGroceryShareText([
      GroceryItem(
        id: '1',
        name: 'Milk',
        qtyLabel: '1L',
        estimatedPrice: 2.5,
        isPurchased: true,
        monthKey: '2026-12',
        updatedAt: '2026-12-28T00:00:00.000Z',
      ),
      GroceryItem(
        id: '2',
        name: 'Eggs',
        qtyLabel: '',
        estimatedPrice: 3.0,
        isPurchased: false,
        monthKey: '2026-12',
        updatedAt: '2026-12-28T00:00:00.000Z',
      ),
    ], '2026-12');

    expect(text, contains('KitchenAI Grocery List (2026-12)'));
    expect(text, contains('Milk (1L)'));
    expect(text, contains(r'$2.50'));
    expect(text, contains(r'*Budget:* $5.50'));
    expect(text, contains(r'*Purchased:* $2.50'));
    expect(text, contains(r'*Remaining:* $3.00'));
  });
}
