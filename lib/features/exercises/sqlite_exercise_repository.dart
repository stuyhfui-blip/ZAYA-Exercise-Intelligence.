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
    String? muscleId,
    String? equipmentId,
    int limit = 30,
    int offset = 0,
  }) async {
    final term = query.trim().replaceAll(RegExp(r'[%_\\]'), '');
    final like = '%$term%';
    final where = <String>[
      '(e.name_en LIKE ? OR m.name_en LIKE ? OR m.name_ar LIKE ?)',
    ];
    final args = <Object>[like, like, like];
    if (muscleId != null) {
      // A group also matches all of its subdivisions.
      where.add(
        'em.muscle_id IN (WITH RECURSIVE t(id) AS (SELECT ? UNION '
        'SELECT c.id FROM muscles c JOIN t ON c.parent_id = t.id) '
        'SELECT id FROM t)',
      );
      args.add(muscleId);
    }
    if (equipmentId != null) {
      where.add('eq.equipment_id = ?');
      args.add(equipmentId);
    }
    final rows = await _db.rawQuery(
      'SELECT e.*, em.muscle_id, eq.equipment_id FROM exercises e '
      "LEFT JOIN exercise_muscles em ON em.exercise_id = e.id AND em.role = 'primary' "
      'LEFT JOIN muscles m ON m.id = em.muscle_id '
      'LEFT JOIN exercise_equipment eq ON eq.exercise_id = e.id '
      'WHERE ${where.join(' AND ')} '
      'ORDER BY e.name_en LIMIT ? OFFSET ?',
      [...args, limit, offset],
    );
    return [
      for (final r in rows)
        Exercise(
          id: r['id']! as String,
          nameEn: r['name_en']! as String,
          nameAr: r['name_ar'] as String?,
          status: ContentStatus.values.byName(r['status']! as String),
          muscleId: r['muscle_id'] as String?,
          equipmentId: r['equipment_id'] as String?,
        ),
    ];
  }
}
