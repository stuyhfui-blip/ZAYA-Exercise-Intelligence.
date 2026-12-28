import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../core/taxonomy.dart';

/// Returns one message per problem; an empty list means the data is valid.
List<String> validate(List<Map<String, dynamic>> records) {
  final muscleIds = {for (final m in muscles) m.$1};
  final equipmentIds = {for (final e in equipment) e.$1};
  final seen = <String>{};
  final errors = <String>[];
  for (final r in records) {
    final id = r['id'] as String? ?? '';
    if (id.isEmpty || !seen.add(id)) errors.add('bad or duplicate id: $id');
    if ((r['name_en'] as String? ?? '').trim().isEmpty) {
      errors.add('$id: missing name');
    }
    if (!muscleIds.contains(r['muscle'])) errors.add('$id: unknown muscle');
    if (!equipmentIds.contains(r['equipment'])) {
      errors.add('$id: unknown equipment');
    }
  }
  return errors;
}

/// Inserts new records as drafts. Existing records are never overwritten.
Future<void> importExercises(Database db, String json) async {
  final records = (jsonDecode(json) as List).cast<Map<String, dynamic>>();
  final errors = validate(records);
  if (errors.isNotEmpty) throw FormatException(errors.join('\n'));
  final categoryIds = {for (final c in categories) c.$1};
  const backMuscles = {'lats', 'traps', 'middle_back'};

  await db.transaction((txn) async {
    final batch = txn.batch();
    void add(String table, Map<String, Object?> row) => batch.insert(
          table,
          row,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
    for (final r in records) {
      final id = r['id'] as String;
      final muscle = r['muscle'] as String;
      add('exercises', {'id': id, 'name_en': r['name_en']});
      add('exercise_muscles',
          {'exercise_id': id, 'muscle_id': muscle, 'role': 'primary'});
      add('exercise_equipment',
          {'exercise_id': id, 'equipment_id': r['equipment']});
      final category = backMuscles.contains(muscle) ? 'back' : muscle;
      if (categoryIds.contains(category)) {
        add('exercise_categories',
            {'exercise_id': id, 'category_id': category});
      }
    }
    await batch.commit(noResult: true);
  });
}
