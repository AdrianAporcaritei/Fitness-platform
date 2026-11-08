import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/coach/workouts/library/workout_draft.dart';
import 'package:flutter_test/flutter_test.dart';

ExerciseListItem item(String id) => ExerciseListItem(
  id: id,
  name: 'Ex $id',
  primaryMuscleGroup: MuscleGroup.chest,
  secondaryMuscleGroups: const [],
  scope: ExerciseScope.global,
);

WorkoutDraft draftOf(int n) {
  var d = WorkoutDraft.empty().withName('W');
  for (var i = 0; i < n; i++) {
    d = d.addExercise(item('e$i'));
  }
  return d;
}

List<int?> groups(WorkoutDraft d) => [for (final e in d.exercises) e.group];
List<String> ids(WorkoutDraft d) => [for (final e in d.exercises) e.exerciseId];

void main() {
  group('operations', () {
    test('addExercise appends with one default set and unique keys', () {
      final d = draftOf(3);
      expect(d.exercises.length, 3);
      expect(d.exercises.first.sets, [const DraftSet()]);
      expect(d.exercises.map((e) => e.key).toSet().length, 3);
    });

    test('keys stay unique across fromWorkout and addExercise', () {
      final w = Workout(
        id: 'w',
        name: 'n',
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        exercises: [
          for (var i = 0; i < 2; i++)
            WorkoutExercise(
              exerciseId: 'x$i',
              name: 'X',
              primaryMuscleGroup: MuscleGroup.back,
              scope: ExerciseScope.global,
              deleted: false,
              sets: const [
                WorkoutSet(
                  setType: SetType.working,
                  reps: 5,
                  actualReps: null,
                  actualWeightKg: null,
                  actualRpe: null,
                  completedAt: null,
                ),
              ],
            ),
        ],
      );
      final d = WorkoutDraft.fromWorkout(w).addExercise(item('n'));
      expect(d.exercises.map((e) => e.key).toSet().length, 3);
    });

    test('addExercise at 30 exercises returns the same draft', () {
      final d = draftOf(30);
      expect(identical(d.addExercise(item('x')), d), isTrue);
    });

    test('addSet at 20 sets returns the same draft', () {
      var d = draftOf(1);
      for (var i = 0; i < 25; i++) {
        d = d.addSet(0);
      }
      expect(d.exercises[0].sets.length, 20);
      expect(identical(d.addSet(0), d), isTrue);
    });

    test('addSet copies the last set', () {
      var d = draftOf(1).updateSet(
        0,
        0,
        const DraftSet(
          setType: SetType.drop,
          reps: '8',
          weight: '50',
          rpe: '9',
        ),
      );
      d = d.addSet(0);
      expect(d.exercises[0].sets.length, 2);
      expect(d.exercises[0].sets[1], d.exercises[0].sets[0]);
    });

    test('removeSet keeps at least one', () {
      var d = draftOf(1).addSet(0);
      d = d.removeSet(0, 0);
      expect(d.exercises[0].sets.length, 1);
      expect(d.removeSet(0, 0).exercises[0].sets.length, 1);
    });

    test('updateExercise, toggleCollapsed, setAllCollapsed', () {
      var d = draftOf(2).updateExercise(0, rest: '90', notes: 'hi');
      expect(d.exercises[0].rest, '90');
      expect(d.exercises[0].notes, 'hi');
      d = d.toggleCollapsed(1);
      expect(d.exercises[1].collapsed, isTrue);
      d = d.setAllCollapsed(true);
      expect(d.exercises.every((e) => e.collapsed), isTrue);
      d = d.setAllCollapsed(false);
      expect(d.exercises.any((e) => e.collapsed), isFalse);
    });

    test('withName and withDescription', () {
      final d = draftOf(1).withName('A').withDescription('B');
      expect((d.name, d.description), ('A', 'B'));
    });
  });

  group('groups', () {
    test('groupWithNext joins two', () {
      final d = draftOf(3).groupWithNext(0);
      expect(groups(d)[0], isNotNull);
      expect(groups(d)[0], groups(d)[1]);
      expect(groups(d)[2], isNull);
    });

    test('groupWithNext twice makes a group of three', () {
      final d = draftOf(3).groupWithNext(0).groupWithNext(1);
      expect(groups(d).toSet().length, 1);
      expect(groups(d)[0], isNotNull);
    });

    test('groupWithNext merges two groups', () {
      final d = draftOf(4).groupWithNext(0).groupWithNext(2).groupWithNext(1);
      expect(groups(d).toSet().length, 1);
      expect(groups(d)[0], isNotNull);
    });

    test('groupWithNext on the last exercise is a no-op', () {
      final d = draftOf(2);
      expect(identical(d.groupWithNext(1), d), isTrue);
    });

    test('ungroup removes the whole group', () {
      final d = draftOf(3).groupWithNext(0).groupWithNext(1).ungroup(1);
      expect(groups(d), [null, null, null]);
    });

    test('removing the middle of a group of three keeps the other two', () {
      final d = draftOf(3).groupWithNext(0).groupWithNext(1).removeExercise(1);
      expect(groups(d)[0], isNotNull);
      expect(groups(d)[0], groups(d)[1]);
    });

    test('removing one of a pair ungroups the other', () {
      final d = draftOf(3).groupWithNext(0).removeExercise(0);
      expect(groups(d), [null, null]);
    });

    test(
      'moving a grouped exercise away ungroups it, rest stays consecutive',
      () {
        final d = draftOf(4)
            .groupWithNext(0)
            .groupWithNext(1)
            .moveExercise(0, 3);
        expect(ids(d), ['e1', 'e2', 'e3', 'e0']);
        expect(groups(d)[0], isNotNull);
        expect(groups(d)[0], groups(d)[1]);
        expect(groups(d)[2], isNull);
        expect(groups(d)[3], isNull);
      },
    );

    test('moving within a group keeps it', () {
      final d = draftOf(3).groupWithNext(0).groupWithNext(1).moveExercise(0, 2);
      expect(ids(d), ['e1', 'e2', 'e0']);
      expect(groups(d).toSet().length, 1);
      expect(groups(d)[0], isNotNull);
    });

    test(
      'moving into the middle of another group never breaks consecutiveness',
      () {
        final d = draftOf(4)
            .groupWithNext(1)
            .groupWithNext(2)
            .moveExercise(0, 1);
        expect(ids(d), ['e1', 'e0', 'e2', 'e3']);
        // e0 sits between e1 and e2/e3: it is ungrouped, e1 alone is ungrouped
        expect(groups(d)[1], isNull);
        expect(groups(d)[0], isNull);
        expect(groups(d)[2], groups(d)[3]);
      },
    );

    test('moving an ungrouped exercise out of range is a no-op', () {
      final d = draftOf(2);
      expect(identical(d.moveExercise(0, 5), d), isTrue);
    });
  });

  group('localErrors', () {
    WorkoutDraft valid() => draftOf(1);
    WorkoutDraft withSet(DraftSet s) => valid().updateSet(0, 0, s);

    test('valid draft has none', () => expect(valid().localErrors(), isEmpty));

    test('name', () {
      expect(valid().withName('  ').localErrors(), {'name': 'REQUIRED'});
      expect(valid().withName('a' * 121).localErrors(), {'name': 'TOO_LONG'});
      expect(valid().withName('a' * 120).localErrors(), isEmpty);
    });

    test('description and notes length', () {
      expect(valid().withDescription('a' * 2001).localErrors(), {
        'description': 'TOO_LONG',
      });
      expect(valid().updateExercise(0, notes: 'a' * 1001).localErrors(), {
        'exercises[0].coachNotes': 'TOO_LONG',
      });
    });

    test('no exercises', () {
      expect(WorkoutDraft.empty().withName('x').localErrors(), {
        'exercises': 'REQUIRED',
      });
    });

    test('too many exercises and sets', () {
      final base = draftOf(30);
      final many = WorkoutDraft(
        name: 'x',
        exercises: [...base.exercises, base.exercises.first],
      );
      expect(many.localErrors()['exercises'], 'TOO_MANY');
      final e = base.exercises.first;
      final sets = WorkoutDraft(
        name: 'x',
        exercises: [e.copyWith(sets: List.filled(21, const DraftSet()))],
      );
      expect(sets.localErrors(), {'exercises[0].sets': 'TOO_MANY'});
    });

    test('reps', () {
      String? r(String v) =>
          withSet(DraftSet(reps: v)).localErrors()['exercises[0].sets[0].reps'];
      expect(r(''), 'REQUIRED');
      expect(r('0'), 'OUT_OF_RANGE');
      expect(r('101'), 'OUT_OF_RANGE');
      expect(r('abc'), 'OUT_OF_RANGE');
      expect(r('8,5'), 'OUT_OF_RANGE');
      expect(r('100'), isNull);
      expect(r('1'), isNull);
    });

    test('weight', () {
      String? w(String v) =>
          withSet(DraftSet(weight: v))
              .localErrors()['exercises[0].sets[0].weightKg'];
      expect(w(''), isNull);
      expect(w('0'), isNull);
      expect(w('62,5'), isNull);
      expect(w('1000'), isNull);
      expect(w('1000,5'), 'OUT_OF_RANGE');
      expect(w('-1'), 'OUT_OF_RANGE');
      expect(w('x'), 'OUT_OF_RANGE');
    });

    test('rpe range and 0.5 step with comma', () {
      String? r(String v) =>
          withSet(DraftSet(rpe: v)).localErrors()['exercises[0].sets[0].rpe'];
      expect(r(''), isNull);
      expect(r('7,5'), isNull);
      expect(r('7.5'), isNull);
      expect(r('10'), isNull);
      expect(r('1'), isNull);
      expect(r('7,3'), 'OUT_OF_RANGE');
      expect(r('0,5'), 'OUT_OF_RANGE');
      expect(r('10,5'), 'OUT_OF_RANGE');
    });

    test('rest', () {
      String? r(String v) => valid()
          .updateExercise(0, rest: v)
          .localErrors()['exercises[0].restSeconds'];
      expect(r(''), isNull);
      expect(r('0'), isNull);
      expect(r('600'), isNull);
      expect(r('601'), 'OUT_OF_RANGE');
      expect(r('1,5'), 'OUT_OF_RANGE');
      expect(r('-1'), 'OUT_OF_RANGE');
    });
  });

  group('toRequest and equality', () {
    test('toRequest parses comma decimals and trims', () {
      final d = draftOf(1)
          .withName('  Push  ')
          .withDescription('   ')
          .updateExercise(0, rest: ' 90 ', notes: ' go ')
          .updateSet(
            0,
            0,
            const DraftSet(reps: ' 8 ', weight: '62,5', rpe: '7,5'),
          );
      expect(d.localErrors(), isEmpty);
      final r = d.toRequest();
      expect(r.name, 'Push');
      expect(r.description, isNull);
      expect(r.exercises[0].restSeconds, 90);
      expect(r.exercises[0].coachNotes, 'go');
      expect(r.exercises[0].sets[0].reps, 8);
      expect(r.exercises[0].sets[0].weightKg, 62.5);
      expect(r.exercises[0].sets[0].rpe, 7.5);
    });

    test('empty optional cells become null', () {
      final r = draftOf(1).toRequest();
      expect(r.exercises[0].restSeconds, isNull);
      expect(r.exercises[0].coachNotes, isNull);
      expect(r.exercises[0].supersetGroup, isNull);
      expect(r.exercises[0].sets[0].weightKg, isNull);
      expect(r.exercises[0].sets[0].rpe, isNull);
    });

    test('fromWorkout round-trips through toRequest', () {
      final w = Workout(
        id: 'w',
        name: 'Legs',
        description: 'desc',
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        exercises: [
          WorkoutExercise(
            exerciseId: 'a',
            name: 'A',
            primaryMuscleGroup: MuscleGroup.quadriceps,
            scope: ExerciseScope.global,
            deleted: true,
            supersetGroup: 1,
            restSeconds: 60,
            coachNotes: 'n',
            sets: const [
              WorkoutSet(
                setType: SetType.warmup,
                reps: 12,
                weightKg: 60.5,
                rpe: 7.5,
                actualReps: null,
                actualWeightKg: null,
                actualRpe: null,
                completedAt: null,
              ),
              WorkoutSet(
                setType: SetType.working,
                reps: 5,
                weightKg: 60,
                actualReps: null,
                actualWeightKg: null,
                actualRpe: null,
                completedAt: null,
              ),
            ],
          ),
          WorkoutExercise(
            exerciseId: 'b',
            name: 'B',
            primaryMuscleGroup: MuscleGroup.back,
            scope: ExerciseScope.global,
            deleted: false,
            supersetGroup: 1,
            sets: const [
              WorkoutSet(
                setType: SetType.failure,
                reps: 3,
                actualReps: null,
                actualWeightKg: null,
                actualRpe: null,
                completedAt: null,
              ),
            ],
          ),
        ],
      );
      final d = WorkoutDraft.fromWorkout(w);
      expect(d.exercises[0].sets[0].weight, '60.5');
      expect(d.exercises[0].sets[1].weight, '60');
      expect(d.exercises[1].sets[0].weight, '');
      expect(d.exercises[1].rest, '');
      expect(d.exercises[0].deleted, isTrue);
      final r = d.toRequest();
      expect(r.name, 'Legs');
      expect(r.description, 'desc');
      expect(r.exercises.length, 2);
      expect(r.exercises[0].exerciseId, 'a');
      expect(r.exercises[0].supersetGroup, 1);
      expect(r.exercises[1].supersetGroup, 1);
      expect(r.exercises[0].restSeconds, 60);
      expect(r.exercises[0].coachNotes, 'n');
      expect(r.exercises[0].sets[0].setType, SetType.warmup);
      expect(r.exercises[0].sets[0].weightKg, 60.5);
      expect(r.exercises[0].sets[0].rpe, 7.5);
      expect(r.exercises[0].sets[1].weightKg, 60);
      expect(r.exercises[1].restSeconds, isNull);
      expect(r.exercises[1].coachNotes, isNull);
      expect(r.exercises[1].sets[0].weightKg, isNull);
      expect(r.exercises[0].sets[1].rpe, isNull);
    });

    test('sameContentAs ignores collapsed and key', () {
      final a = draftOf(2);
      expect(a.sameContentAs(a.setAllCollapsed(true)), isTrue);
      expect(a.sameContentAs(draftOf(2)), isTrue);
      expect(a == a.setAllCollapsed(true), isFalse);
      expect(a.sameContentAs(a.withName('other')), isFalse);
      expect(a.sameContentAs(a.updateExercise(0, rest: '5')), isFalse);
    });

    test('value equality', () {
      expect(const DraftSet(), const DraftSet());
      expect(const DraftSet().hashCode, const DraftSet().hashCode);
      final a = draftOf(1);
      expect(a, WorkoutDraft(name: a.name, exercises: a.exercises));
    });
  });

  group('deep equality and relabelling', () {
    DraftExercise fresh({
      String key = 'k',
      int? group,
      String notes = '',
      bool deleted = false,
      String weight = '',
    }) => DraftExercise(
      key: key,
      exerciseId: 'id',
      name: 'N',
      primaryMuscleGroup: MuscleGroup.chest,
      deleted: deleted,
      group: group,
      notes: notes,
      sets: [
        DraftSet(reps: '8', weight: weight),
        DraftSet(rpe: '8'),
      ],
    );

    WorkoutDraft of(DraftExercise e) =>
        WorkoutDraft(name: 'n', description: 'd', exercises: [e]);

    test('equal drafts built from fresh lists', () {
      final a = of(fresh());
      final b = of(fresh());
      expect(identical(a.exercises, b.exercises), isFalse);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.sameContentAs(b), isTrue);
      expect(a == of(fresh(weight: '5')), isFalse);
    });

    test('sameContentAs detects each kind of change', () {
      final a = of(fresh());
      expect(a.sameContentAs(of(fresh(group: 1))), isFalse);
      expect(a.sameContentAs(of(fresh(weight: '5'))), isFalse);
      expect(a.sameContentAs(of(fresh(notes: 'x'))), isFalse);
      expect(a.sameContentAs(of(fresh(deleted: true))), isFalse);
    });

    WorkoutDraft fromGroups(List<int?> labels) => WorkoutDraft.fromWorkout(
      Workout(
        id: 'w',
        name: 'n',
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        exercises: [
          for (var i = 0; i < labels.length; i++)
            WorkoutExercise(
              exerciseId: 'e$i',
              name: 'E',
              primaryMuscleGroup: MuscleGroup.back,
              scope: ExerciseScope.global,
              deleted: false,
              supersetGroup: labels[i],
              sets: const [
                WorkoutSet(
                  setType: SetType.working,
                  reps: 5,
                  actualReps: null,
                  actualWeightKg: null,
                  actualRpe: null,
                  completedAt: null,
                ),
              ],
            ),
        ],
      ),
    );

    void expectTwoDistinctRuns(WorkoutDraft d, int first, int second) {
      final g = groups(d);
      expect(g[first], isNotNull);
      expect(g[first], g[first + 1]);
      expect(g[second], isNotNull);
      expect(g[second], g[second + 1]);
      expect(g[first], isNot(g[second]));
    }

    test('fromWorkout relabels two runs sharing one label', () {
      final d = fromGroups([1, 1, null, 1, 1]);
      expectTwoDistinctRuns(d, 0, 3);
      expect(groups(d)[2], isNull);
      final sent = [for (final e in d.toRequest().exercises) e.supersetGroup];
      expect(sent[0], sent[1]);
      expect(sent[3], sent[4]);
      expect(sent[0], isNot(sent[3]));
      expect(sent[2], isNull);
    });

    test('moveExercise splitting a group gives distinct labels', () {
      final d = fromGroups([null, 2, 2, 2, 2]).moveExercise(0, 2);
      expect(groups(d)[2], isNull);
      expectTwoDistinctRuns(d, 0, 3);
    });
  });
}
