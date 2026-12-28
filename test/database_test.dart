import 'package:flutter_test/flutter_test.dart';
import 'package:kitchen_ai/data/db/database.dart';
import 'package:sqflite/sqflite.dart' show inMemoryDatabasePath;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() => sqfliteFfiInit());

  late KitchenDatabase db;

  setUp(() async {
    db = await KitchenDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    // Keep tests isolated even if the in-memory database handle is shared.
    for (final table in const <String>[
      'fridge_items',
      'grocery_items',
      'life_hacks',
      'recipes',
    ]) {
      await db.raw.rawDelete('DELETE FROM $table');
    }
  });

  tearDown(() async => db.close());

  test('seeds 10 recipes and 10 life hacks on first launch', () async {
    final recipes = await db.recipes.all();
    final hacks = await db.hacks.all();

    expect(recipes, hasLength(10));
    expect(hacks, hasLength(10));
    expect(recipes.first.ingredients, isNotEmpty);
    expect(recipes.first.steps, isNotEmpty);
    expect(hacks.map((hack) => hack.category).toSet(), {
      'Kitchen',
      'Cleaning',
      'Storage',
      'Money Saving',
    });
  });

  test('adds and removes fridge items', () async {
    final added = await db.fridge.add(
      name: 'Eggs',
      category: 'Dairy',
      quantity: '6',
    );
    expect((await db.fridge.all()).map((item) => item.id), [added.id]);

    await db.fridge.remove(added.id);
    expect(await db.fridge.all(), isEmpty);
  });

  test('persists favorite and saved toggles', () async {
    final recipe = (await db.recipes.all()).first;
    final hack = (await db.hacks.all()).first;

    await db.recipes.toggleFavorite(recipe.id);
    await db.hacks.toggleSaved(hack.id);

    final updatedRecipes = await db.recipes.all();
    final updatedHacks = await db.hacks.all();
    expect(
      updatedRecipes.firstWhere((item) => item.id == recipe.id).isFavorite,
      !recipe.isFavorite,
    );
    expect(
      updatedHacks.firstWhere((item) => item.id == hack.id).isSaved,
      !hack.isSaved,
    );
  });

  test('grocery items are grouped by month and purchased state persists',
      () async {
    await db.grocery.add(name: 'Milk', estimatedPrice: 3.5, monthKey: '2026-12');
    await db.grocery.add(name: 'Bread', estimatedPrice: 2.0, monthKey: '2026-11');

    final december = await db.grocery.byMonth('2026-12');
    expect(december, hasLength(1));
    expect(december.single.name, 'Milk');
    expect(december.single.estimatedPrice, 3.5);

    await db.grocery.setPurchased(december.single.id, true);
    expect((await db.grocery.byMonth('2026-12')).single.isPurchased, isTrue);

    await db.grocery.remove(december.single.id);
    expect(await db.grocery.byMonth('2026-12'), isEmpty);
  });

  test('addMissing skips names already on the same month list', () async {
    await db.grocery.add(name: 'Oil', monthKey: '2026-12');
    final added = await db.grocery.addMissing(
      ['oil', 'Onion', 'SALT', 'onion', '  salt '],
      '2026-12',
    );

    expect(added, 2);
    final items = await db.grocery.byMonth('2026-12');
    expect(items.map((item) => item.name).toList(), ['Oil', 'Onion', 'SALT']);
    expect(items.every((item) => item.estimatedPrice == 0), isTrue);
  });
}
