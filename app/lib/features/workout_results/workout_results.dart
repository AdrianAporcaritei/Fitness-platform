import '../../core/api/generated/export.dart';

/// One set of a results view: what the coach planned and what the client
/// logged. [done] is false for a set the client did not tick.
class ResultSet {
  const ResultSet({
    required this.setType,
    required this.plannedReps,
    this.plannedWeightKg,
    this.plannedRpe,
    required this.done,
    this.actualReps,
    this.actualWeightKg,
    this.actualRpe,
  });

  final SetType setType;
  final int plannedReps;
  final num? plannedWeightKg;
  final num? plannedRpe;
  final bool done;
  final int? actualReps;
  final num? actualWeightKg;
  final num? actualRpe;
}

class ResultExercise {
  const ResultExercise({
    required this.name,
    this.supersetGroup,
    required this.sets,
  });

  final String name;
  final int? supersetGroup;
  final List<ResultSet> sets;
}

/// Read-only view model of a workout's execution, shared by the client's
/// workout page and the coach's booking / plan workout pages.
class WorkoutResults {
  const WorkoutResults({
    required this.status,
    this.perceivedExertion,
    this.clientNotes,
    this.rating,
    required this.exercises,
  });

  final WorkoutStatus status;
  final int? perceivedExertion;

  /// The finishing comment, or the skip reason when [status] is skipped.
  final String? clientNotes;
  final int? rating;
  final List<ResultExercise> exercises;

  factory WorkoutResults.fromClient(ClientWorkoutResponse w) => WorkoutResults(
    status: w.status,
    perceivedExertion: w.perceivedExertion,
    clientNotes: w.clientNotes,
    rating: w.rating,
    exercises: [
      for (final e in w.exercises)
        ResultExercise(
          name: e.exerciseName,
          supersetGroup: e.supersetGroup,
          sets: [
            for (final s in e.sets)
              ResultSet(
                setType: s.setType,
                plannedReps: s.plannedReps,
                plannedWeightKg: s.plannedWeightKg,
                plannedRpe: s.plannedRpe,
                done: s.done,
                actualReps: s.actualReps,
                actualWeightKg: s.actualWeightKg,
                actualRpe: s.actualRpe,
              ),
          ],
        ),
    ],
  );

  factory WorkoutResults.fromScheduled(ScheduledWorkout w) => WorkoutResults(
    status: w.status,
    perceivedExertion: w.perceivedExertion,
    clientNotes: w.clientNotes,
    rating: w.rating,
    exercises: _coachExercises(w.exercises),
  );

  /// [PlanWorkout] carries no status, so the caller passes it (e.g. from the
  /// plan's `PlanWorkoutSummary`).
  factory WorkoutResults.fromPlan(
    PlanWorkout w, {
    required WorkoutStatus status,
  }) => WorkoutResults(
    status: status,
    perceivedExertion: w.perceivedExertion,
    clientNotes: w.clientNotes,
    rating: w.rating,
    exercises: _coachExercises(w.exercises),
  );
}

List<ResultExercise> _coachExercises(List<WorkoutExercise> exercises) => [
  for (final e in exercises)
    ResultExercise(
      name: e.name,
      supersetGroup: e.supersetGroup,
      sets: [
        for (final s in e.sets)
          ResultSet(
            setType: s.setType,
            plannedReps: s.reps,
            plannedWeightKg: s.weightKg,
            plannedRpe: s.rpe,
            // A ticked set carries the moment it was ticked.
            done: s.completedAt != null,
            actualReps: s.actualReps,
            actualWeightKg: s.actualWeightKg,
            actualRpe: s.actualRpe,
          ),
      ],
    ),
];
