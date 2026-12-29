enum ContentStatus { draft, underReview, approved, published, archived }

class Muscle {
  const Muscle({required this.id, required this.nameEn, this.nameAr});
  final String id;
  final String nameEn;
  final String? nameAr;
}

class Exercise {
  const Exercise({
    required this.id,
    required this.nameEn,
    this.nameAr,
    this.status = ContentStatus.draft,
    this.muscleId,
    this.equipmentId,
  });
  final String? muscleId;
  final String? equipmentId;

  /// Permanent ID, never derived from a translated name.
  final String id;
  final String nameEn;
  final String? nameAr;
  final ContentStatus status;
}

abstract interface class ExerciseRepository {
  Future<int> count();

  /// Matches English names, or Arabic and English muscle names.
  Future<List<Exercise>> search(
    String query, {
    String? muscleId,
    String? equipmentId,
    int limit,
    int offset,
  });
}
