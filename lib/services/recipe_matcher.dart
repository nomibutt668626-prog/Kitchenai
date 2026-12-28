import '../data/models/models.dart';

/// Normalizes an ingredient name for matching against the user's fridge.
///
/// Handles case, extra whitespace, and common plural endings (eggs -> egg,
/// tomatoes -> tomato, berries -> berry).
String normalizeIngredient(String raw) {
  var value = raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  if (value.endsWith('oes') && value.length > 4) {
    value = value.substring(0, value.length - 2);
  } else if (value.endsWith('ies') && value.length > 4) {
    value = '${value.substring(0, value.length - 3)}y';
  } else if (value.endsWith('ss') ||
      value.endsWith('us') ||
      value.endsWith('is')) {
    // Keep words like "oil" / "couscous" intact.
  } else if (value.endsWith('s') && value.length > 3) {
    value = value.substring(0, value.length - 1);
  }
  return value;
}

class RecipeMatch {
  const RecipeMatch({
    required this.recipe,
    required this.matched,
    required this.missing,
  });

  final Recipe recipe;
  final List<String> matched;
  final List<String> missing;

  int get missingCount => missing.length;
  int get totalCount => matched.length + missing.length;
  double get matchRatio =>
      totalCount == 0 ? 1 : matched.length / totalCount;
}

/// Matches [recipes] against normalized [fridgeIngredientNames], sorted by
/// fewest missing ingredients, then highest match ratio, then title.
List<RecipeMatch> matchRecipes(
  Iterable<Recipe> recipes,
  Iterable<String> fridgeIngredientNames,
) {
  final available = fridgeIngredientNames
      .map(normalizeIngredient)
      .where((value) => value.isNotEmpty)
      .toSet();

  final matches = recipes
      .map((recipe) => _matchOne(recipe, available))
      .toList(growable: false);

  matches.sort((a, b) {
    final byMissing = a.missingCount.compareTo(b.missingCount);
    if (byMissing != 0) return byMissing;
    final byRatio = b.matchRatio.compareTo(a.matchRatio);
    if (byRatio != 0) return byRatio;
    return a.recipe.title.toLowerCase().compareTo(b.recipe.title.toLowerCase());
  });
  return matches;
}

RecipeMatch _matchOne(Recipe recipe, Set<String> available) {
  final seen = <String>{};
  final matched = <String>[];
  final missing = <String>[];

  for (final ingredient in recipe.ingredients) {
    final key = normalizeIngredient(ingredient);
    if (key.isEmpty || !seen.add(key)) continue;
    if (available.contains(key)) {
      matched.add(ingredient);
    } else {
      missing.add(ingredient);
    }
  }
  return RecipeMatch(recipe: recipe, matched: matched, missing: missing);
}

class RecipeMatcher {
  const RecipeMatcher(this.fridgeIngredientNames);

  factory RecipeMatcher.fromFridge(Iterable<FridgeItem> items) =>
      RecipeMatcher(items.map((item) => item.name));

  final Iterable<String> fridgeIngredientNames;

  RecipeMatch match(Recipe recipe) =>
      matchRecipes([recipe], fridgeIngredientNames).single;

  List<RecipeMatch> matchAll(Iterable<Recipe> recipes) =>
      matchRecipes(recipes, fridgeIngredientNames);
}
