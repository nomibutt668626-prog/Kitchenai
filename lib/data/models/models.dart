import 'dart:convert';

int _idCounter = 0;

String newId() => '${DateTime.now().microsecondsSinceEpoch}_${++_idCounter}';

String nowIsoUtc() => DateTime.now().toUtc().toIso8601String();

/// Current month key used to group grocery lists, e.g. "2026-12".
String currentMonthKey({DateTime? now}) {
  final date = now ?? DateTime.now();
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}';
}

List<String> decodeStringList(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return decoded.map((item) => item.toString()).toList(growable: false);
    }
  } catch (_) {
    // Fall through to empty list for malformed seed/import data.
  }
  return const <String>[];
}

class FridgeItem {
  const FridgeItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String category;
  final String quantity;
  final String updatedAt;

  factory FridgeItem.fromMap(Map<String, Object?> map) => FridgeItem(
        id: map['id'] as String,
        name: map['name'] as String,
        category: map['category'] as String? ?? 'Other',
        quantity: map['quantity'] as String? ?? '',
        updatedAt: map['updated_at'] as String? ?? '',
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'quantity': quantity,
        'updated_at': updatedAt,
      };
}

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.category,
    required this.prepMinutes,
    required this.ingredients,
    required this.steps,
    required this.healthNote,
    required this.isFavorite,
  });

  final String id;
  final String title;
  final String category;
  final int prepMinutes;
  final List<String> ingredients;
  final List<String> steps;
  final String healthNote;
  final bool isFavorite;

  factory Recipe.fromMap(Map<String, Object?> map) => Recipe(
        id: map['id'] as String,
        title: map['title'] as String,
        category: map['category'] as String? ?? '',
        prepMinutes: (map['prep_minutes'] as num?)?.toInt() ?? 0,
        ingredients: decodeStringList((map['ingredients_json'] as String?) ?? '[]'),
        steps: decodeStringList((map['steps_json'] as String?) ?? '[]'),
        healthNote: map['health_note'] as String? ?? '',
        isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'category': category,
        'prep_minutes': prepMinutes,
        'ingredients_json': jsonEncode(ingredients),
        'steps_json': jsonEncode(steps),
        'health_note': healthNote,
        'is_favorite': isFavorite ? 1 : 0,
      };
}

class LifeHack {
  const LifeHack({
    required this.id,
    required this.title,
    required this.category,
    required this.tipBody,
    required this.isSaved,
  });

  final String id;
  final String title;
  final String category;
  final String tipBody;
  final bool isSaved;

  factory LifeHack.fromMap(Map<String, Object?> map) => LifeHack(
        id: map['id'] as String,
        title: map['title'] as String,
        category: map['category'] as String? ?? '',
        tipBody: map['tip_body'] as String? ?? '',
        isSaved: (map['is_saved'] as int? ?? 0) == 1,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'category': category,
        'tip_body': tipBody,
        'is_saved': isSaved ? 1 : 0,
      };
}

class GroceryItem {
  const GroceryItem({
    required this.id,
    required this.name,
    required this.qtyLabel,
    required this.estimatedPrice,
    required this.isPurchased,
    required this.monthKey,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String qtyLabel;
  final double estimatedPrice;
  final bool isPurchased;
  final String monthKey;
  final String updatedAt;

  factory GroceryItem.fromMap(Map<String, Object?> map) => GroceryItem(
        id: map['id'] as String,
        name: map['name'] as String,
        qtyLabel: map['qty_label'] as String? ?? '',
        estimatedPrice: (map['estimated_price'] as num?)?.toDouble() ?? 0,
        isPurchased: (map['is_purchased'] as int? ?? 0) == 1,
        monthKey: map['month_key'] as String? ?? '',
        updatedAt: map['updated_at'] as String? ?? '',
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'qty_label': qtyLabel,
        'estimated_price': estimatedPrice,
        'is_purchased': isPurchased ? 1 : 0,
        'month_key': monthKey,
        'updated_at': updatedAt,
      };
}
