import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:knott/core/database/database_helper.dart';

bool _isInitialized = false;

void initializeFfiDatabase() {
  if (_isInitialized) return;

  sqfliteFfiInit();

  sqflite.databaseFactory = databaseFactoryFfi;

  _isInitialized = true;
}

Future<void> resetTestDatabase() async {
  await DatabaseHelper.instance.close();

  final databasePath = path.join(await sqflite.getDatabasesPath(), 'notes.db');

  await sqflite.deleteDatabase(databasePath);

  await DatabaseHelper.instance.database;
}

Future<void> closeTestDatabase() async {
  await DatabaseHelper.instance.close();
}
