import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_exercise_intelligence/app.dart';
import 'package:zaya_exercise_intelligence/features/exercises/exercise.dart';

class FakeRepository implements ExerciseRepository {
  @override
  Future<int> count() async => 1;

  @override
  Future<List<Exercise>> search(
    String query, {
    String? muscleId,
    String? equipmentId,
    int limit = 30,
    int offset = 0,
  }) async =>
      const [Exercise(id: 'ex_000001', nameEn: 'Squat')];
}

void main() {
  testWidgets('lists exercises and opens details', (tester) async {
    await tester.pumpWidget(ZayaApp(repository: FakeRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Squat'));
    await tester.pumpAndSettle();
    expect(find.text('تفاصيل التمرين'), findsOneWidget);
  });
}
