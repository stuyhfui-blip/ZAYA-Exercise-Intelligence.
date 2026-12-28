import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_exercise_intelligence/app.dart';
import 'package:zaya_exercise_intelligence/features/exercises/exercise.dart';

class FakeRepository implements ExerciseRepository {
  @override
  Future<int> count() async => 3;

  @override
  Future<List<Exercise>> search(String query,
          {int limit = 30, int offset = 0}) async =>
      const [];
}

void main() {
  testWidgets('dashboard shows the repository count', (tester) async {
    await tester.pumpWidget(ZayaApp(repository: FakeRepository()));
    await tester.pumpAndSettle();
    expect(find.text('Exercises in database: 3'), findsOneWidget);
  });
}
