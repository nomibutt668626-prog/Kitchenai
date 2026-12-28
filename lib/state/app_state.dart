import 'package:flutter/foundation.dart';

import '../data/db/database.dart';
import '../data/models/models.dart';
import '../services/grocery_budget.dart';

/// Holds the app's local-first state, loaded from and persisted to SQLite.
class AppState extends ChangeNotifier {
  AppState(this.database);

  final KitchenDatabase database;

  List<FridgeItem> fridgeItems = const <FridgeItem>[];
  List<Recipe> recipes = const <Recipe>[];
  List<LifeHack> hacks = const <LifeHack>[];
  List<GroceryItem> groceryItems = const <GroceryItem>[];
  String monthKey = currentMonthKey();
  bool isLoading = true;
  String? errorMessage;

  BudgetSummary get budget => calculateBudget(groceryItems);

  Future<void> initialize() => reload(showLoading: true);

  Future<void> reload({bool showLoading = false}) async {
    if (showLoading) {
      isLoading = true;
      notifyListeners();
    }
    errorMessage = null;
    try {
      monthKey = currentMonthKey();
      final fridge = await database.fridge.all();
      final recipeList = await database.recipes.all();
      final hackList = await database.hacks.all();
      final groceryList = await database.grocery.byMonth(monthKey);
      fridgeItems = fridge;
      recipes = recipeList;
      hacks = hackList;
      groceryItems = groceryList;
    } catch (error) {
      errorMessage = error.toString();
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> addFridgeItem({
    required String name,
    String category = 'Other',
    String quantity = '',
  }) async {
    if (name.trim().isEmpty) return;
    await database.fridge.add(
      name: name,
      category: category,
      quantity: quantity,
    );
    await reload();
  }

  Future<void> removeFridgeItem(String id) async {
    await database.fridge.remove(id);
    await reload();
  }

  Future<void> toggleRecipeFavorite(String id) async {
    await database.recipes.toggleFavorite(id);
    await reload();
  }

  Future<void> toggleHackSaved(String id) async {
    await database.hacks.toggleSaved(id);
    await reload();
  }

  Future<void> addGroceryItem({
    required String name,
    String qtyLabel = '',
    double estimatedPrice = 0,
  }) async {
    if (name.trim().isEmpty) return;
    await database.grocery.add(
      name: name,
      qtyLabel: qtyLabel,
      estimatedPrice: estimatedPrice,
      monthKey: monthKey,
    );
    await reload();
  }

  Future<void> setGroceryPurchased(String id, bool purchased) async {
    await database.grocery.setPurchased(id, purchased);
    await reload();
  }

  Future<void> removeGroceryItem(String id) async {
    await database.grocery.remove(id);
    await reload();
  }

  Future<int> addMissingToGrocery(List<String> names) async {
    final added = await database.grocery.addMissing(names, monthKey);
    await reload();
    return added;
  }
}
