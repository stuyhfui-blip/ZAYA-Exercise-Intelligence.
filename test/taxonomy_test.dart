import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zaya_exercise_intelligence/core/database.dart';
import 'package:zaya_exercise_intelligence/core/taxonomy.dart';

void main() {
  sqfliteFfiInit();

  test('source labels map to known IDs', () {
    final muscleIds = {for (final m in muscles) m.$1};
    final equipmentIds = {for (final e in equipment) e.$1};
    expect(muscleIds.containsAll(sourceMuscles.values), isTrue);
    expect(equipmentIds.containsAll(sourceEquipment.values), isTrue);
  });

  test('upgrade from v1 seeds the taxonomy', () async {
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, v) => migrate(db, 0, v),
      ),
    );
    await migrate(db, 1, 2);
    expect((await db.query('muscles')).length, muscles.length);
    expect((await db.query('equipment')).length, equipment.length);
    expect((await db.query('categories')).length, categories.length);
    await db.close();
  });
}
