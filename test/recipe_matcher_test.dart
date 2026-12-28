import 'package:flutter_test/flutter_test.dart';
import 'package:kitchen_ai/data/models/models.dart';
import 'package:kitchen_ai/services/recipe_matcher.dart';

Recipe _recipe(
  String id,
  List<String> ingredients, {
  String title = 'Dish',
}) =>
    Recipe(
      id: id,
      title: title,
      category: 'Test',
      prepMinutes: 10,
      ingredients: ingredients,
      steps: const <String>['Cook it.'],
      healthNote: '',
      isFavorite: false,
    );

void main() {
  group('normalizeIngredient', () {
    test('lowercases, trims, and collapses whitespace', () {
      expect(normalizeIngredient('  Olive   Oil '), 'olive oil');
    });

    test('reduces common plurals to singular', () {
      expect(normalizeIngredient('EGGS'), 'egg');
      expect(normalizeIngredient('Tomatoes'), 'tomato');
      expect(normalizeIngredient('Potatoes'), 'potato');
      expect(normalizeIngredient('Strawberries'), 'strawberry');
    });
  });

  group('matchRecipes', () {
    test('reports zero missing when all ingredients are in the fridge', () {
      final recipes = [_recipe('r1', ['eggs', 'salt'])];
      final match = matchRecipes(recipes, ['Eggs', '  SALT ']).single;

      expect(match.missingCount, 0);
      expect(match.matched, ['eggs', 'salt']);
      expect(match.missing, isEmpty);
      expect(match.matchRatio, 1.0);
    });

    test('counts and lists missing ingredients', () {
      final recipes = [_recipe('r1', ['eggs', 'tomatoes', 'onion'])];
      final match = matchRecipes(recipes, ['egg']).single;

      expect(match.missingCount, 2);
      expect(match.missing, ['tomatoes', 'onion']);
      expect(match.matchRatio, closeTo(1 / 3, 0.0001));
    });

    test('sorts by fewest missing ingredients first', () {
      final recipes = [
        _recipe('r1', ['eggs', 'milk', 'flour'], title: 'Cake'),
        _recipe('r2', ['eggs', 'salt'], title: 'Omelette'),
        _recipe('r3', ['eggs'], title: 'Boiled Egg'),
      ];
      final matches = matchRecipes(recipes, ['eggs', 'salt']);

      expect(matches.map((m) => m.recipe.id).toList(), ['r3', 'r2', 'r1']);
    });

    test('duplicate fridge items do not duplicate matched ingredients', () {
      final recipes = [_recipe('r1', ['eggs', 'milk'])];
      final match = matchRecipes(recipes, ['eggs', 'EGGS', 'eggs']).single;

      expect(match.matched, ['eggs']);
      expect(match.missing, ['milk']);
    });

    test('RecipeMatcher.fromFridge works with FridgeItem instances', () {
      const fridge = [
        FridgeItem(
          id: 'f1',
          name: 'Eggs',
          category: 'Dairy',
          quantity: '6',
          updatedAt: '2026-12-27T00:00:00.000Z',
        ),
      ];
      final matcher = RecipeMatcher.fromFridge(fridge);
      final match = matcher.match(_recipe('r1', ['eggs', 'cheese']));

      expect(match.missingCount, 1);
      expect(match.missing, ['cheese']);
    });
  });
}
