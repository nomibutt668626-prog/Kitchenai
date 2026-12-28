import 'package:sqflite/sqflite.dart';

import '../models/models.dart';

class FridgeRepository {
  const FridgeRepository(this._db);

  final Database _db;

  Future<List<FridgeItem>> all() async {
    final rows = await _db.query(
      'fridge_items',
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(FridgeItem.fromMap).toList(growable: false);
  }

  Future<FridgeItem> add({
    required String name,
    String category = 'Other',
    String quantity = '',
  }) async {
    final trimmedName = name.trim();
    final trimmedCategory = category.trim();
    final item = FridgeItem(
      id: newId(),
      name: trimmedName,
      category: trimmedCategory.isEmpty ? 'Other' : trimmedCategory,
      quantity: quantity.trim(),
      updatedAt: nowIsoUtc(),
    );
    await _db.insert('fridge_items', item.toMap());
    return item;
  }

  Future<void> remove(String id) async {
    await _db.delete('fridge_items', where: 'id = ?', whereArgs: [id]);
  }
}
