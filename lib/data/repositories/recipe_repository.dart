import 'package:sqflite/sqflite.dart';

import '../models/models.dart';

class RecipeRepository {
  const RecipeRepository(this._db);

  final Database _db;

  Future<List<Recipe>> all() async {
    final rows = await _db.query('recipes', orderBy: 'title COLLATE NOCASE ASC');
    return rows.map(Recipe.fromMap).toList(growable: false);
  }

  Future<void> toggleFavorite(String id) async {
    await _db.rawUpdate(
      'UPDATE recipes SET is_favorite = CASE is_favorite WHEN 1 THEN 0 ELSE 1 END WHERE id = ?',
      [id],
    );
  }
}
