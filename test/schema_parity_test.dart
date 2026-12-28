import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kitchen_ai/data/db/schema.dart';

String _withoutComments(String sql) => sql
    .split('\n')
    .where((line) => !line.trim().startsWith('--'))
    .join('\n')
    .trim();

void main() {
  test('SCHEMA.sql stays in sync with lib/data/db/schema.dart', () {
    // Works when tests run from the project root (flutter test default).
    var file = File('SCHEMA.sql');
    if (!file.existsSync()) {
      file = File('../SCHEMA.sql');
    }
    expect(
      file.existsSync(),
      isTrue,
      reason: 'Run flutter test from the kitchen_ai project root.',
    );

    final parts = file.readAsStringSync().split('-- === SEED DATA ===');
    expect(parts, hasLength(2));

    expect(_withoutComments(parts[0]), _withoutComments(kSchemaSql));
    expect(_withoutComments(parts[1]), _withoutComments(kSeedSql));
  });

  test('splitSqlStatements keeps semicolons inside string literals', () {
    final statements = splitSqlStatements('''
      -- a comment with a semicolon; ignored
      INSERT INTO t (body) VALUES ('first; second');
      INSERT INTO t (body) VALUES ('it''s; fine');
    ''');

    expect(statements, [
      "INSERT INTO t (body) VALUES ('first; second')",
      "INSERT INTO t (body) VALUES ('it''s; fine')",
    ]);
  });
}
