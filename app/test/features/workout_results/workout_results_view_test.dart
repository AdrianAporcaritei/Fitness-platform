import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/workout_results/workout_results.dart';
import 'package:ana_fit_lab/features/workout_results/workout_results_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';
import '../../support/widget_harness.dart';

void main() {
  testWidgets('notDoneForUnticked', (t) async {
    final booking = ScheduledWorkout.fromJson(
      scheduledWorkoutJson(
        status: 'COMPLETED',
        perceivedExertion: 6,
        clientNotes: 'Knee felt off',
        rating: 3,
        exercises: [
          workoutExerciseJson(
            sets: [
              workoutSetJson(
                actualReps: 8,
                actualWeightKg: 60,
                completedAt: '2026-11-04T10:00:00Z',
              ),
              workoutSetJson(),
            ],
          ),
        ],
      ),
    );
    final results = WorkoutResults.fromScheduled(booking);
    expect(results.status, WorkoutStatus.completed);
    expect(results.exercises.single.name, 'Back Squat');
    expect(results.exercises.single.sets.map((s) => s.done), [true, false]);

    await pumpWidgetInApp(t, WorkoutResultsView(results: results));
    expect(find.text('Back Squat'), findsOneWidget);
    expect(find.text('Not done'), findsOneWidget);
    expect(find.text('Effort 6/10'), findsOneWidget);
    expect(find.text('Client note'), findsOneWidget);
    expect(find.text('Knee felt off'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsNWidgets(3));
  });

  testWidgets('plannedVsActual', (t) async {
    final planWorkout = PlanWorkout.fromJson(
      planWorkoutJson(
        exercises: [
          workoutExerciseJson(
            name: 'Bench Press',
            sets: [
              workoutSetJson(
                reps: 8,
                weightKg: 60,
                rpe: 8,
                actualReps: 7,
                actualWeightKg: 62.5,
                actualRpe: 9,
                completedAt: '2026-11-04T10:00:00Z',
              ),
            ],
          ),
        ],
      ),
    );
    final results = WorkoutResults.fromPlan(
      planWorkout,
      status: WorkoutStatus.inProgress,
    );
    expect(results.status, WorkoutStatus.inProgress);

    await pumpWidgetInApp(t, WorkoutResultsView(results: results));
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('8 × 60 kg · RPE 8'), findsOneWidget);
    expect(find.text('7 × 62.5 kg · RPE 9'), findsOneWidget);
    expect(find.text('Not done'), findsNothing);
  });
}
