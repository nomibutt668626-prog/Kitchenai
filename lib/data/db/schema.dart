/// Canonical SQLite DDL and seed data for KitchenAI.
///
/// Kept verbatim in sync with SCHEMA.sql at the repository root;
/// test/schema_parity_test.dart verifies the two never drift.

const String kSchemaSql = '''
CREATE TABLE IF NOT EXISTS fridge_items (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT 'Other',
  quantity TEXT NOT NULL DEFAULT '',
  updated_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_fridge_items_name ON fridge_items (name COLLATE NOCASE);
CREATE INDEX IF NOT EXISTS idx_fridge_items_category ON fridge_items (category);

CREATE TABLE IF NOT EXISTS recipes (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  category TEXT NOT NULL,
  prep_minutes INTEGER NOT NULL CHECK (prep_minutes >= 0),
  ingredients_json TEXT NOT NULL,
  steps_json TEXT NOT NULL,
  health_note TEXT NOT NULL DEFAULT '',
  is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1))
);

CREATE INDEX IF NOT EXISTS idx_recipes_category ON recipes (category);

CREATE TABLE IF NOT EXISTS life_hacks (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  category TEXT NOT NULL,
  tip_body TEXT NOT NULL,
  is_saved INTEGER NOT NULL DEFAULT 0 CHECK (is_saved IN (0, 1))
);

CREATE INDEX IF NOT EXISTS idx_life_hacks_category ON life_hacks (category);

CREATE TABLE IF NOT EXISTS grocery_items (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  qty_label TEXT NOT NULL DEFAULT '',
  estimated_price REAL NOT NULL DEFAULT 0 CHECK (estimated_price >= 0),
  is_purchased INTEGER NOT NULL DEFAULT 0 CHECK (is_purchased IN (0, 1)),
  month_key TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_grocery_items_month ON grocery_items (month_key, name COLLATE NOCASE);
''';

const String kSeedSql = '''
INSERT OR IGNORE INTO recipes (id, title, category, prep_minutes, ingredients_json, steps_json, health_note, is_favorite) VALUES
('r01', 'Egg & Tomato Stir-Fry', 'Quick', 10, '["eggs","tomatoes","onion","oil","salt"]', '["Warm oil in a pan and soften the onion for 2 minutes.","Add chopped tomatoes and cook until juicy.","Scramble in the eggs, season with salt, and serve hot."]', 'Protein-rich and light; use less oil for a heart-friendly meal.', 0),
('r02', 'Garlic Butter Rice', 'Quick', 15, '["rice","butter","garlic","salt"]', '["Cook the rice until fluffy.","Melt butter in a pan and gently fry minced garlic.","Toss the rice in garlic butter and season with salt."]', 'Comforting side dish; pair with vegetables for a balanced plate.', 0),
('r03', 'Creamy Oat Porridge', 'Breakfast', 8, '["oats","milk","banana","honey"]', '["Simmer oats with milk for 5 minutes, stirring often.","Slice the banana over the top.","Finish with a drizzle of honey."]', 'Whole-grain oats keep you full and support steady energy.', 0),
('r04', 'Lentil Soup', 'Soup', 30, '["lentils","carrot","onion","tomatoes","salt"]', '["Rinse lentils and chop the vegetables.","Saute onion and carrot, then add tomatoes and lentils.","Cover with water, simmer 20 minutes, and season with salt."]', 'High in plant protein and fiber; very budget friendly.', 0),
('r05', 'Chicken & Veggie Skillet', 'Main', 25, '["chicken","broccoli","carrot","oil","salt"]', '["Cut chicken into bite-size pieces and sear in oil.","Add broccoli and sliced carrot and cook until tender.","Season with salt and serve with rice or bread."]', 'Balanced protein and vegetables in one pan.', 0),
('r06', 'Cheese Omelette', 'Breakfast', 7, '["eggs","cheese","butter","salt"]', '["Whisk eggs with a pinch of salt.","Melt butter in a non-stick pan over low heat.","Pour in eggs, sprinkle cheese, and fold when set."]', 'Quick protein boost; add spinach if you have it.', 0),
('r07', 'Potato & Onion Hash', 'Side', 20, '["potatoes","onion","oil","salt"]', '["Dice potatoes and thinly slice the onion.","Pan-fry potatoes in oil until golden, about 12 minutes.","Add onion, cook 3 more minutes, and season with salt."]', 'Uses pantry staples; crisp up with minimal oil.', 0),
('r08', 'Yogurt Fruit Bowl', 'Breakfast', 5, '["yogurt","banana","apple","honey"]', '["Spoon yogurt into a bowl.","Chop the banana and apple into small pieces.","Top with fruit and a drizzle of honey."]', 'No cooking needed; good for gut health and calcium.', 1),
('r09', 'Tomato Pasta', 'Main', 20, '["pasta","tomatoes","garlic","oil","cheese"]', '["Boil pasta until al dente and reserve a cup of water.","Gently fry garlic in oil, then add chopped tomatoes.","Toss pasta in the sauce and finish with grated cheese."]', 'Simple pantry meal; whole-wheat pasta adds fiber.', 0),
('r10', 'Veggie Fried Rice', 'Main', 18, '["rice","eggs","carrot","peas","oil","salt"]', '["Heat oil and scramble the eggs, then set aside.","Stir-fry diced carrot and peas for 3 minutes.","Add leftover rice and eggs, toss well, and season with salt."]', 'Great way to use leftover rice and clear the fridge.', 0);

INSERT OR IGNORE INTO life_hacks (id, title, category, tip_body, is_saved) VALUES
('h01', 'Keep Cut Apples Fresh', 'Kitchen', 'Rub cut apple slices with a little lemon juice, then store in a sealed box in the fridge to slow browning for hours.', 0),
('h02', 'Chill Onions Before Cutting', 'Kitchen', 'Place the onion in the freezer for 10 minutes before slicing to reduce the stinging fumes.', 0),
('h03', 'Revive Stale Bread', 'Kitchen', 'Sprinkle a few drops of water on stale bread and warm it at 180 C for 5 minutes to bring back the crust.', 0),
('h04', 'Peel Garlic Faster', 'Kitchen', 'Place a garlic clove under the flat side of a wide knife and press gently; the skin slips right off.', 0),
('h05', 'Steam Clean the Microwave', 'Cleaning', 'Microwave a bowl of water with a slice of lemon for 3 minutes, then wipe the softened splatters with a cloth.', 0),
('h06', 'Deodorize the Cutting Board', 'Cleaning', 'Scrub the board with coarse salt and half a lemon, then rinse; it lifts odors and stains naturally.', 0),
('h07', 'Keep Herbs Fresh Longer', 'Storage', 'Stand fresh herbs in a glass with a little water, cover loosely with a bag, and refrigerate.', 0),
('h08', 'Freeze Herbs in Oil', 'Storage', 'Chop leftover herbs, pack into an ice cube tray, cover with olive oil, and freeze for instant flavor.', 1),
('h09', 'Shop Only From a List', 'Money Saving', 'Write the weekly list before opening the fridge and stick to it to avoid impulse buys and duplicate items.', 0),
('h10', 'Cook Once, Eat Twice', 'Money Saving', 'Double dinner portions and pack the extra for next-day lunch to cut both food waste and spending.', 0);
''';

/// Splits a SQL script into individual executable statements.
///
/// Quote-aware so semicolons inside string literals are preserved, and strips
/// line comments starting with `--`.
List<String> splitSqlStatements(String sql) {
  final statements = <String>[];
  final buffer = StringBuffer();
  var inString = false;
  var inLineComment = false;

  for (var i = 0; i < sql.length; i++) {
    final char = sql[i];
    if (inLineComment) {
      if (char == '\n') {
        inLineComment = false;
        buffer.write(char);
      }
      continue;
    }
    if (inString) {
      buffer.write(char);
      if (char == "'") {
        if (i + 1 < sql.length && sql[i + 1] == "'") {
          buffer.write(sql[++i]);
        } else {
          inString = false;
        }
      }
      continue;
    }
    if (char == '-' && i + 1 < sql.length && sql[i + 1] == '-') {
      inLineComment = true;
      i++;
      continue;
    }
    if (char == "'") {
      inString = true;
      buffer.write(char);
      continue;
    }
    if (char == ';') {
      final statement = buffer.toString().trim();
      if (statement.isNotEmpty) statements.add(statement);
      buffer.clear();
      continue;
    }
    buffer.write(char);
  }

  final trailing = buffer.toString().trim();
  if (trailing.isNotEmpty) statements.add(trailing);
  return statements;
}
