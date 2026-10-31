import '../../../../core/api/generated/export.dart';

/// Most exercises in one workout (spec §3–4).
const maxDraftExercises = 30;

/// Most sets in one exercise.
const maxDraftSets = 20;

int _keyCounter = 0;

/// A local id, unique within the running app (so also within any draft).
String _newKey() => 'ex${_keyCounter++}';

bool _listEq<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

String _numText(num? v) {
  if (v == null) return '';
  if (v == v.truncate()) return v.truncate().toString();
  return v.toString();
}

final _intRe = RegExp(r'^\d+$');
final _decimalRe = RegExp(r'^(\d+([.,]\d*)?|[.,]\d+)$');

int? _parseInt(String text) {
  final t = text.trim();
  return _intRe.hasMatch(t) ? int.tryParse(t) : null;
}

double? _parseDecimal(String text) {
  final t = text.trim();
  if (!_decimalRe.hasMatch(t)) return null;
  return double.tryParse(t.replaceAll(',', '.'));
}

/// One set as typed in the editor (cell texts, not parsed).
class DraftSet {
  const DraftSet({
    this.setType = SetType.working,
    this.reps = '10',
    this.weight = '',
    this.rpe = '',
  });

  final SetType setType;
  final String reps;
  final String weight;
  final String rpe;

  DraftSet copyWith({
    SetType? setType,
    String? reps,
    String? weight,
    String? rpe,
  }) => DraftSet(
    setType: setType ?? this.setType,
    reps: reps ?? this.reps,
    weight: weight ?? this.weight,
    rpe: rpe ?? this.rpe,
  );

  @override
  bool operator ==(Object other) =>
      other is DraftSet &&
      other.setType == setType &&
      other.reps == reps &&
      other.weight == weight &&
      other.rpe == rpe;

  @override
  int get hashCode => Object.hash(setType, reps, weight, rpe);
}

class DraftExercise {
  const DraftExercise({
    required this.key,
    required this.exerciseId,
    required this.name,
    this.primaryMuscleGroup,
    this.deleted = false,
    this.group,
    this.rest = '',
    this.notes = '',
    required this.sets,
    this.collapsed = false,
  });

  /// Local unique id for widgets and reordering; never sent to the server.
  final String key;
  final String exerciseId;
  final String name;
  final MuscleGroup? primaryMuscleGroup;
  final bool deleted;

  /// Superset label; exercises sharing a label form one consecutive run.
  final int? group;
  final String rest;
  final String notes;
  final List<DraftSet> sets;
  final bool collapsed;

  DraftExercise copyWith({
    int? Function()? group,
    String? rest,
    String? notes,
    List<DraftSet>? sets,
    bool? collapsed,
  }) => DraftExercise(
    key: key,
    exerciseId: exerciseId,
    name: name,
    primaryMuscleGroup: primaryMuscleGroup,
    deleted: deleted,
    group: group != null ? group() : this.group,
    rest: rest ?? this.rest,
    notes: notes ?? this.notes,
    sets: sets ?? this.sets,
    collapsed: collapsed ?? this.collapsed,
  );

  bool _sameContentAs(DraftExercise o) =>
      o.exerciseId == exerciseId &&
      o.name == name &&
      o.primaryMuscleGroup == primaryMuscleGroup &&
      o.deleted == deleted &&
      o.group == group &&
      o.rest == rest &&
      o.notes == notes &&
      _listEq(o.sets, sets);

  @override
  bool operator ==(Object other) =>
      other is DraftExercise &&
      other.key == key &&
      other.collapsed == collapsed &&
      _sameContentAs(other);

  @override
  int get hashCode => Object.hash(
    key,
    exerciseId,
    name,
    primaryMuscleGroup,
    deleted,
    group,
    rest,
    notes,
    Object.hashAll(sets),
    collapsed,
  );
}

/// Immutable editable state of the workout editor page.
class WorkoutDraft {
  const WorkoutDraft({
    this.name = '',
    this.description = '',
    this.exercises = const [],
  });

  factory WorkoutDraft.empty() => const WorkoutDraft();

  factory WorkoutDraft.fromWorkout(Workout w) => WorkoutDraft(
    name: w.name,
    description: w.description ?? '',
    exercises: [
      for (final e in w.exercises)
        DraftExercise(
          key: _newKey(),
          exerciseId: e.exerciseId,
          name: e.name,
          primaryMuscleGroup: e.primaryMuscleGroup,
          deleted: e.deleted,
          group: e.supersetGroup,
          rest: e.restSeconds?.toString() ?? '',
          notes: e.coachNotes ?? '',
          sets: [
            for (final s in e.sets)
              DraftSet(
                setType: s.setType,
                reps: s.reps.toString(),
                weight: _numText(s.weightKg),
                rpe: _numText(s.rpe),
              ),
          ],
        ),
    ],
  )._normalized();

  final String name;
  final String description;
  final List<DraftExercise> exercises;

  WorkoutDraft _with({
    String? name,
    String? description,
    List<DraftExercise>? exercises,
  }) => WorkoutDraft(
    name: name ?? this.name,
    description: description ?? this.description,
    exercises: exercises ?? this.exercises,
  );

  /// Makes every group one consecutive run of at least two exercises with a
  /// label of its own.
  WorkoutDraft _normalized() {
    final list = exercises;
    final out = <DraftExercise>[];
    final used = <int>{};
    var next =
        1 +
        list.fold<int>(
          0,
          (m, e) => e.group != null && e.group! > m ? e.group! : m,
        );
    var i = 0;
    while (i < list.length) {
      final g = list[i].group;
      var j = i + 1;
      if (g != null) {
        while (j < list.length && list[j].group == g) {
          j++;
        }
      }
      if (g == null || j - i < 2) {
        out.add(
          list[i].group == null ? list[i] : list[i].copyWith(group: () => null),
        );
        j = i + 1;
      } else {
        var label = g;
        if (!used.add(label)) {
          label = next++;
          used.add(label);
        }
        for (var k = i; k < j; k++) {
          out.add(
            list[k].group == label
                ? list[k]
                : list[k].copyWith(group: () => label),
          );
        }
      }
      i = j;
    }
    return _with(exercises: out);
  }

  WorkoutDraft withName(String v) => _with(name: v);

  WorkoutDraft withDescription(String v) => _with(description: v);

  WorkoutDraft addExercise(ExerciseListItem item) {
    if (exercises.length >= maxDraftExercises) return this;
    return _with(
      exercises: [
        ...exercises,
        DraftExercise(
          key: _newKey(),
          exerciseId: item.id,
          name: item.name,
          primaryMuscleGroup: item.primaryMuscleGroup,
          sets: const [DraftSet()],
        ),
      ],
    );
  }

  WorkoutDraft removeExercise(int i) {
    if (i < 0 || i >= exercises.length) return this;
    return _with(exercises: [...exercises]..removeAt(i))._normalized();
  }

  /// Moves the exercise at [from] so it ends up at index [to] of the result.
  WorkoutDraft moveExercise(int from, int to) {
    final n = exercises.length;
    if (from < 0 || from >= n || to < 0 || to >= n || from == to) return this;
    final list = [...exercises];
    final moved = list.removeAt(from);
    list.insert(to, moved);
    final g = moved.group;
    if (g != null) {
      final keeps =
          (to > 0 && list[to - 1].group == g) ||
          (to < n - 1 && list[to + 1].group == g);
      if (!keeps) list[to] = moved.copyWith(group: () => null);
    }
    return _with(exercises: list)._normalized();
  }

  WorkoutDraft groupWithNext(int i) {
    if (i < 0 || i + 1 >= exercises.length) return this;
    final a = exercises[i].group;
    final b = exercises[i + 1].group;
    final label =
        a ??
        b ??
        1 + exercises.fold<int>(0, (m, e) => (e.group ?? 0) > m ? e.group! : m);
    return _with(
      exercises: [
        for (var k = 0; k < exercises.length; k++)
          if (k == i ||
              k == i + 1 ||
              (a != null && exercises[k].group == a) ||
              (b != null && exercises[k].group == b))
            exercises[k].copyWith(group: () => label)
          else
            exercises[k],
      ],
    )._normalized();
  }

  WorkoutDraft ungroup(int i) {
    if (i < 0 || i >= exercises.length) return this;
    final g = exercises[i].group;
    if (g == null) return this;
    return _with(
      exercises: [
        for (final e in exercises)
          e.group == g ? e.copyWith(group: () => null) : e,
      ],
    );
  }

  WorkoutDraft _mapExercise(int i, DraftExercise Function(DraftExercise) f) {
    if (i < 0 || i >= exercises.length) return this;
    return _with(
      exercises: [
        for (var k = 0; k < exercises.length; k++)
          k == i ? f(exercises[k]) : exercises[k],
      ],
    );
  }

  WorkoutDraft addSet(int i) {
    if (i < 0 || i >= exercises.length) return this;
    final e = exercises[i];
    if (e.sets.length >= maxDraftSets) return this;
    final last = e.sets.isEmpty ? const DraftSet() : e.sets.last;
    return _mapExercise(i, (e) => e.copyWith(sets: [...e.sets, last]));
  }

  WorkoutDraft removeSet(int i, int j) {
    if (i < 0 || i >= exercises.length) return this;
    final e = exercises[i];
    if (e.sets.length <= 1 || j < 0 || j >= e.sets.length) return this;
    return _mapExercise(i, (e) => e.copyWith(sets: [...e.sets]..removeAt(j)));
  }

  WorkoutDraft updateSet(int i, int j, DraftSet s) {
    if (i < 0 || i >= exercises.length) return this;
    if (j < 0 || j >= exercises[i].sets.length) return this;
    return _mapExercise(
      i,
      (e) => e.copyWith(
        sets: [for (var k = 0; k < e.sets.length; k++) k == j ? s : e.sets[k]],
      ),
    );
  }

  WorkoutDraft updateExercise(int i, {String? rest, String? notes}) =>
      _mapExercise(i, (e) => e.copyWith(rest: rest, notes: notes));

  WorkoutDraft toggleCollapsed(int i) =>
      _mapExercise(i, (e) => e.copyWith(collapsed: !e.collapsed));

  WorkoutDraft setAllCollapsed(bool collapsed) => _with(
    exercises: [for (final e in exercises) e.copyWith(collapsed: collapsed)],
  );

  /// Only call when [localErrors] is empty.
  WorkoutRequest toRequest() {
    String? optional(String s) {
      final t = s.trim();
      return t.isEmpty ? null : t;
    }

    return WorkoutRequest(
      name: name.trim(),
      description: optional(description),
      exercises: [
        for (final e in exercises)
          WorkoutExerciseRequest(
            exerciseId: e.exerciseId,
            supersetGroup: e.group,
            restSeconds: optional(e.rest) == null ? null : _parseInt(e.rest),
            coachNotes: optional(e.notes),
            sets: [
              for (final s in e.sets)
                WorkoutSetRequest(
                  setType: s.setType,
                  reps: _parseInt(s.reps)!,
                  weightKg: optional(s.weight) == null
                      ? null
                      : _parseDecimal(s.weight),
                  rpe: optional(s.rpe) == null ? null : _parseDecimal(s.rpe),
                ),
            ],
          ),
      ],
    );
  }

  /// Field path (server paths) to error code, for what the app can check alone.
  Map<String, String> localErrors() {
    final errors = <String, String>{};
    final n = name.trim();
    if (n.isEmpty) {
      errors['name'] = 'REQUIRED';
    } else if (n.length > 120) {
      errors['name'] = 'TOO_LONG';
    }
    if (description.trim().length > 2000) errors['description'] = 'TOO_LONG';
    if (exercises.isEmpty) {
      errors['exercises'] = 'REQUIRED';
    } else if (exercises.length > maxDraftExercises) {
      errors['exercises'] = 'TOO_MANY';
    }
    for (var i = 0; i < exercises.length; i++) {
      final e = exercises[i];
      final p = 'exercises[$i]';
      if (e.rest.trim().isNotEmpty) {
        final r = _parseInt(e.rest);
        if (r == null || r < 0 || r > 600) {
          errors['$p.restSeconds'] = 'OUT_OF_RANGE';
        }
      }
      if (e.notes.trim().length > 1000) errors['$p.coachNotes'] = 'TOO_LONG';
      if (e.sets.length > maxDraftSets) errors['$p.sets'] = 'TOO_MANY';
      for (var j = 0; j < e.sets.length; j++) {
        final s = e.sets[j];
        final sp = '$p.sets[$j]';
        if (s.reps.trim().isEmpty) {
          errors['$sp.reps'] = 'REQUIRED';
        } else {
          final r = _parseInt(s.reps);
          if (r == null || r < 1 || r > 100) {
            errors['$sp.reps'] = 'OUT_OF_RANGE';
          }
        }
        if (s.weight.trim().isNotEmpty) {
          final w = _parseDecimal(s.weight);
          if (w == null || w < 0 || w > 1000) {
            errors['$sp.weightKg'] = 'OUT_OF_RANGE';
          }
        }
        if (s.rpe.trim().isNotEmpty) {
          final r = _parseDecimal(s.rpe);
          if (r == null ||
              r < 1 ||
              r > 10 ||
              (r * 2) != (r * 2).roundToDouble()) {
            errors['$sp.rpe'] = 'OUT_OF_RANGE';
          }
        }
      }
    }
    return errors;
  }

  /// Equal ignoring `collapsed` and `key`; used for "changed since load".
  bool sameContentAs(WorkoutDraft other) =>
      other.name == name &&
      other.description == description &&
      other.exercises.length == exercises.length &&
      Iterable<int>.generate(exercises.length)
          .every((i) => exercises[i]._sameContentAs(other.exercises[i]));

  @override
  bool operator ==(Object other) =>
      other is WorkoutDraft &&
      other.name == name &&
      other.description == description &&
      _listEq(other.exercises, exercises);

  @override
  int get hashCode => Object.hash(name, description, Object.hashAll(exercises));
}
