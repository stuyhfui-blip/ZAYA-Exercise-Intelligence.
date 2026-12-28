import 'package:sqflite/sqflite.dart';

import 'taxonomy.dart';

const schemaVersion = 2;

/// Append a list per new version; never edit a released one.
const migrations = <int, List<String>>{
  1: [
    'CREATE TABLE muscles(id TEXT PRIMARY KEY, name_en TEXT NOT NULL, '
        'name_ar TEXT, parent_id TEXT REFERENCES muscles(id))',
    'CREATE TABLE exercises(id TEXT PRIMARY KEY, name_en TEXT NOT NULL, '
        "name_ar TEXT, status TEXT NOT NULL DEFAULT 'draft')",
  ],
  2: [
    'CREATE TABLE equipment(id TEXT PRIMARY KEY, '
        'name_en TEXT NOT NULL, name_ar TEXT NOT NULL)',
    'CREATE TABLE categories(id TEXT PRIMARY KEY, '
        'name_en TEXT NOT NULL, name_ar TEXT NOT NULL)',
    'CREATE TABLE exercise_muscles('
        'exercise_id TEXT NOT NULL REFERENCES exercises(id), '
        'muscle_id TEXT NOT NULL REFERENCES muscles(id), '
        "role TEXT NOT NULL CHECK(role IN ('primary','secondary','stabilizer')), "
        'PRIMARY KEY(exercise_id, muscle_id))',
    'CREATE TABLE exercise_equipment('
        'exercise_id TEXT NOT NULL REFERENCES exercises(id), '
        'equipment_id TEXT NOT NULL REFERENCES equipment(id), '
        'PRIMARY KEY(exercise_id, equipment_id))',
    'CREATE TABLE exercise_categories('
        'exercise_id TEXT NOT NULL REFERENCES exercises(id), '
        'category_id TEXT NOT NULL REFERENCES categories(id), '
        'PRIMARY KEY(exercise_id, category_id))',
  ],
};

Future<void> migrate(Database db, int from, int to) async {
  for (var v = from + 1; v <= to; v++) {
    for (final sql in migrations[v]!) {
      await db.execute(sql);
    }
    if (v == 2) await _seedTaxonomy(db);
  }
}

Future<void> _seedTaxonomy(Database db) async {
  for (final (id, parent, en, ar) in muscles) {
    await db.insert('muscles',
        {'id': id, 'parent_id': parent, 'name_en': en, 'name_ar': ar});
  }
  for (final (table, rows) in [
    ('equipment', equipment),
    ('categories', categories),
  ]) {
    for (final (id, en, ar) in rows) {
      await db.insert(table, {'id': id, 'name_en': en, 'name_ar': ar});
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
