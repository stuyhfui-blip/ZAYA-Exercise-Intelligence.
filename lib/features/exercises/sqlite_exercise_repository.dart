import 'package:sqflite/sqflite.dart';

import 'exercise.dart';

class SqliteExerciseRepository implements ExerciseRepository {
  SqliteExerciseRepository(this._db);
  final Database _db;

  @override
  Future<int> count() async {
    final rows = await _db.rawQuery('SELECT COUNT(*) AS n FROM exercises');
    return rows.first['n']! as int;
  }
}
