import 'package:sqflite/sqflite.dart';

import '../models/models.dart';

class GroceryRepository {
  const GroceryRepository(this._db);

  final Database _db;

  Future<List<GroceryItem>> byMonth(String monthKey) async {
    final rows = await _db.query(
      'grocery_items',
      where: 'month_key = ?',
      whereArgs: [monthKey],
      orderBy: 'is_purchased ASC, name COLLATE NOCASE ASC',
    );
    return rows.map(GroceryItem.fromMap).toList(growable: false);
  }

  Future<GroceryItem> add({
    required String name,
    String qtyLabel = '',
    double estimatedPrice = 0,
    required String monthKey,
  }) async {
    final item = GroceryItem(
      id: newId(),
      name: name.trim(),
      qtyLabel: qtyLabel.trim(),
      estimatedPrice: estimatedPrice < 0 ? 0 : estimatedPrice,
      isPurchased: false,
      monthKey: monthKey,
      updatedAt: nowIsoUtc(),
    );
    await _db.insert('grocery_items', item.toMap());
    return item;
  }

  /// Adds [names] to [monthKey], skipping entries already on that month's list.
  /// Returns the number of rows actually inserted.
  Future<int> addMissing(List<String> names, String monthKey) async {
    final existing = await _db.query(
      'grocery_items',
      columns: ['name'],
      where: 'month_key = ?',
      whereArgs: [monthKey],
    );
    final seen = <String>{
      for (final row in existing)
        (row['name'] as String).trim().toLowerCase(),
    };

    var added = 0;
    await _db.transaction((txn) async {
      for (final rawName in names) {
        final name = rawName.trim();
        if (name.isEmpty) continue;
        final key = name.toLowerCase();
        if (!seen.add(key)) continue;
        final item = GroceryItem(
          id: newId(),
          name: name,
          qtyLabel: '',
          estimatedPrice: 0,
          isPurchased: false,
          monthKey: monthKey,
          updatedAt: nowIsoUtc(),
        );
        await txn.insert('grocery_items', item.toMap());
        added++;
      }
    });
    return added;
  }

  Future<void> setPurchased(String id, bool purchased) async {
    await _db.update(
      'grocery_items',
      {
        'is_purchased': purchased ? 1 : 0,
        'updated_at': nowIsoUtc(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> remove(String id) async {
    await _db.delete('grocery_items', where: 'id = ?', whereArgs: [id]);
  }
}
