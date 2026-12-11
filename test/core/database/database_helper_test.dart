import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:knott/core/database/database_helper.dart';

import '../../test_helpers/database_test_setup.dart';

void main() {
  setUpAll(initializeFfiDatabase);

  setUp(() async {
    await resetTestDatabase();
  });

  tearDown(closeTestDatabase);

  group('DatabaseHelper', () {
    test('creates database successfully', () async {
      final database = await DatabaseHelper.instance.database;

      expect(database.isOpen, isTrue);
      expect(await database.getVersion(), 1);
    });

    test('creates notes table with required columns', () async {
      final database = await DatabaseHelper.instance.database;

      final result = await database.rawQuery('PRAGMA table_info(notes)');

      final columns = result.map((row) => row['name'] as String).toSet();

      expect(
        columns,
        containsAll([
          'id',
          'title',
          'content',
          'created_at',
          'updated_at',
          'is_pinned',
        ]),
      );
    });

    test('notes table has an empty initial state', () async {
      final database = await DatabaseHelper.instance.database;

      final result = await database.query('notes');

      expect(result, isEmpty);
    });
  });
}
