import 'package:sqflite/sqflite.dart';

import '../models/models.dart';

class HackRepository {
  const HackRepository(this._db);

  final Database _db;

  Future<List<LifeHack>> all() async {
    final rows = await _db.query('life_hacks', orderBy: 'id ASC');
    return rows.map(LifeHack.fromMap).toList(growable: false);
  }

  Future<void> toggleSaved(String id) async {
    await _db.rawUpdate(
      'UPDATE life_hacks SET is_saved = CASE is_saved WHEN 1 THEN 0 ELSE 1 END WHERE id = ?',
      [id],
    );
  }
}
