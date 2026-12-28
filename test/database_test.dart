import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zaya_exercise_intelligence/core/database.dart';
import 'package:zaya_exercise_intelligence/features/exercises/sqlite_exercise_repository.dart';

void main() {
  sqfliteFfiInit();

  test('new database is empty and rejects duplicate IDs', () async {
    final db = await openAppDatabase(databaseFactoryFfi, inMemoryDatabasePath);
    final repo = SqliteExerciseRepository(db);
    expect(await repo.count(), 0);
    final row = {'id': 'ex_000001', 'name_en': 'Squat'};
    await db.insert('exercises', row);
    expect(await repo.count(), 1);
    await expectLater(db.insert('exercises', row), throwsA(anything));
    await db.close();
  });
}
