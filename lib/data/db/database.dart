import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../repositories/fridge_repository.dart';
import '../repositories/grocery_repository.dart';
import '../repositories/hack_repository.dart';
import '../repositories/recipe_repository.dart';
import 'schema.dart';

const int kDatabaseVersion = 1;
const String kDatabaseFileName = 'kitchen_ai.db';

/// Opens (and seeds on first creation) the local KitchenAI database.
///
/// Pass [factory] and `path: inMemoryDatabasePath` to run against an in-memory
/// SQLite database in unit tests (via `sqflite_common_ffi`).
Future<Database> openKitchenDatabase({
  String? path,
  DatabaseFactory? factory,
}) async {
  final dbFactory = factory ?? databaseFactory;
  final dbPath =
      path ?? p.join(await dbFactory.getDatabasesPath(), kDatabaseFileName);
  return dbFactory.openDatabase(
    dbPath,
    options: OpenDatabaseOptions(
      version: kDatabaseVersion,
      onCreate: (db, version) async {
        await _executeStatements(db, kSchemaSql);
        await _executeStatements(db, kSeedSql);
      },
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    ),
  );
}

Future<void> _executeStatements(Database db, String sql) async {
  for (final statement in splitSqlStatements(sql)) {
    await db.execute(statement);
  }
}

/// Thin facade exposing the repositories used by the app.
class KitchenDatabase {
  KitchenDatabase(this._db);

  final Database _db;

  static Future<KitchenDatabase> open({
    String? path,
    DatabaseFactory? factory,
  }) async {
    final db = await openKitchenDatabase(path: path, factory: factory);
    return KitchenDatabase(db);
  }

  Database get raw => _db;

  FridgeRepository get fridge => FridgeRepository(_db);
  RecipeRepository get recipes => RecipeRepository(_db);
  HackRepository get hacks => HackRepository(_db);
  GroceryRepository get grocery => GroceryRepository(_db);

  Future<void> close() => _db.close();
}
