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

  @override
  Future<List<Exercise>> search(
    String query, {
    int limit = 30,
    int offset = 0,
  }) async {
    final term = query.trim().replaceAll(RegExp(r'[%_\\]'), '');
    final like = '%$term%';
    final rows = await _db.rawQuery(
      'SELECT DISTINCT e.* FROM exercises e '
      'LEFT JOIN exercise_muscles em ON em.exercise_id = e.id '
      'LEFT JOIN muscles m ON m.id = em.muscle_id '
      'WHERE e.name_en LIKE ? OR m.name_en LIKE ? OR m.name_ar LIKE ? '
      'ORDER BY e.name_en LIMIT ? OFFSET ?',
      [like, like, like, limit, offset],
    );
    return [
      for (final r in rows)
        Exercise(
          id: r['id']! as String,
          nameEn: r['name_en']! as String,
          nameAr: r['name_ar'] as String?,
          status: ContentStatus.values.byName(r['status']! as String),
        ),
    ];
  }
}
