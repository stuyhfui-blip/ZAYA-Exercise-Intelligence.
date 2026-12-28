import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zaya_exercise_intelligence/core/database.dart';
import 'package:zaya_exercise_intelligence/features/exercises/importer.dart';
import 'package:zaya_exercise_intelligence/features/exercises/sqlite_exercise_repository.dart';

void main() {
  sqfliteFfiInit();

  test('imports 723 drafts once and searches them', () async {
    final db = await openAppDatabase(databaseFactoryFfi, inMemoryDatabasePath);
    final json = File('assets/exercises.json').readAsStringSync();
    await importExercises(db, json);
    await importExercises(db, json);
    final repo = SqliteExerciseRepository(db);
    expect(await repo.count(), 723);
    expect(await repo.search('sit-up'), isNotEmpty);
    expect(await repo.search('الصدر'), isNotEmpty);
    await db.close();
  });

  test('validation reports unknown references', () {
    final errors = validate([
      {'id': 'x', 'name_en': 'A', 'muscle': 'none', 'equipment': 'none'},
    ]);
    expect(errors, hasLength(2));
  });
}
