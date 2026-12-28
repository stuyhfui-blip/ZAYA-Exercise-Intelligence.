import 'package:sqflite/sqflite.dart';

const schemaVersion = 1;

/// Append a list per new version; never edit a released one.
const migrations = <int, List<String>>{
  1: [
    'CREATE TABLE muscles(id TEXT PRIMARY KEY, name_en TEXT NOT NULL, '
        'name_ar TEXT, parent_id TEXT REFERENCES muscles(id))',
    'CREATE TABLE exercises(id TEXT PRIMARY KEY, name_en TEXT NOT NULL, '
        "name_ar TEXT, status TEXT NOT NULL DEFAULT 'draft')",
  ],
};

Future<void> migrate(Database db, int from, int to) async {
  for (var v = from + 1; v <= to; v++) {
    for (final sql in migrations[v]!) {
      await db.execute(sql);
    }
  }
}

Future<Database> openAppDatabase(DatabaseFactory factory, String path) {
  return factory.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: schemaVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, v) => migrate(db, 0, v),
      onUpgrade: migrate,
    ),
  );
}
