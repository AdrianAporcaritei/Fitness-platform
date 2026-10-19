import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/coach/workouts/exercises/exercise_list_query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round-trips every filter through the URL', () {
    final input = {
      'q': 'squat',
      'muscle': 'glutes',
      'equipment': 'barbell',
      'scope': 'mine',
      'page': '3',
    };
    final query = ExerciseListQuery.fromUri(
      Uri.parse('/x?q=squat&muscle=glutes&equipment=barbell&scope=mine&page=3'),
    );
    expect(query.page, 2);
    expect(query.muscle, MuscleGroup.glutes);
    expect(query.equipment, Equipment.barbell);
    expect(query.scope, ExerciseListScope.mine);
    expect(query.toQueryParameters(), input);
  });

  test('defaults are left out of the URL', () {
    expect(const ExerciseListQuery().toQueryParameters(), isEmpty);
    expect(const ExerciseListQuery().hasFilters, isFalse);
  });

  test('unknown values fall back to defaults', () {
    final query = ExerciseListQuery.fromUri(
      Uri.parse('/x?muscle=neck&equipment=rope&scope=x&page=0'),
    );
    expect(query.muscle, isNull);
    expect(query.equipment, isNull);
    expect(query.scope, ExerciseListScope.all);
    expect(query.page, 0);
  });

  test('changing a filter resets the page', () {
    const query = ExerciseListQuery(page: 4, search: 'a');
    expect(query.withMuscle(MuscleGroup.chest).page, 0);
    expect(query.withEquipment(Equipment.cable).page, 0);
    expect(query.withScope(ExerciseListScope.global).page, 0);
    expect(query.withSearch('b').page, 0);
    expect(query.withPage(2).page, 2);
    expect(query.withMuscle(MuscleGroup.chest).search, 'a');
  });
}
