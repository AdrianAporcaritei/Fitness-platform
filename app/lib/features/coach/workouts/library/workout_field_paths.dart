import 'workout_draft.dart';

/// Helpers for the editor's field paths, which are the server's error paths:
/// `name`, `description`, `exercises`, `exercises[i].restSeconds`,
/// `exercises[i].sets[j].reps`, ...
final _exercisePath = RegExp(
  r'^exercises\[(\d+)\](?:\.(\w+)(?:\[(\d+)\]\.(\w+))?)?$',
);

/// The exercise index of an `exercises[i]…` path, else null.
int? exerciseIndexOf(String path) {
  final m = _exercisePath.firstMatch(path);
  return m == null ? null : int.parse(m[1]!);
}

/// [errors] after the edit from [old] to [next]: drops the errors of fields
/// whose value changed, and all of them when exercises or sets were added,
/// removed or moved (paths are by position).
Map<String, String> errorsAfterEdit(
  Map<String, String> errors,
  WorkoutDraft old,
  WorkoutDraft next,
) {
  if (errors.isEmpty) return errors;
  final a = old.exercises;
  final b = next.exercises;
  if (a.length != b.length) return const {};
  for (var i = 0; i < a.length; i++) {
    if (a[i].key != b[i].key || a[i].sets.length != b[i].sets.length) {
      return const {};
    }
  }
  return {
    for (final MapEntry(:key, :value) in errors.entries)
      if (_valueAt(old, key) == _valueAt(next, key)) key: value,
  };
}

/// The edited value at a field path, or null for paths with no own field.
Object? _valueAt(WorkoutDraft d, String path) {
  if (path == 'name') return d.name;
  if (path == 'description') return d.description;
  final m = _exercisePath.firstMatch(path);
  if (m == null) return null;
  final i = int.parse(m[1]!);
  if (i >= d.exercises.length) return null;
  final e = d.exercises[i];
  if (m[3] != null) {
    final j = int.parse(m[3]!);
    if (j >= e.sets.length) return null;
    final s = e.sets[j];
    return switch (m[4]) {
      'setType' => s.setType,
      'reps' => s.reps,
      'weightKg' => s.weight,
      'rpe' => s.rpe,
      _ => null,
    };
  }
  return switch (m[2]) {
    'restSeconds' => e.rest,
    'coachNotes' => e.notes,
    'supersetGroup' => e.group,
    _ => null,
  };
}

/// Orders field paths as they appear on screen (name first, then the cards
/// top to bottom, each card's fields and cells left to right).
int compareFieldPaths(String a, String b) {
  final x = _order(a);
  final y = _order(b);
  for (var k = 0; k < x.length && k < y.length; k++) {
    if (x[k] != y[k]) return x[k].compareTo(y[k]);
  }
  return x.length.compareTo(y.length);
}

List<int> _order(String path) {
  if (path == 'name') return [0];
  if (path == 'description') return [1];
  final m = _exercisePath.firstMatch(path);
  if (m == null) return [2];
  const fields = {'restSeconds': 1, 'coachNotes': 2, 'sets': 3};
  const cells = {'setType': 0, 'reps': 1, 'weightKg': 2, 'rpe': 3};
  return [
    3,
    int.parse(m[1]!),
    fields[m[2]] ?? 0,
    int.tryParse(m[3] ?? '') ?? -1,
    cells[m[4]] ?? -1,
  ];
}

/// Whether the editor shows an error at [path] on a field or card of [d].
/// Other paths (e.g. `exercises[0].sets[1]`, or past the last card) have no
/// place on screen.
bool isShownPath(WorkoutDraft d, String path) {
  const fields = {'name', 'description', 'exercises', 'scheduledDate'};
  if (fields.contains(path)) return true;
  final m = _exercisePath.firstMatch(path);
  if (m == null) return false;
  final i = int.parse(m[1]!);
  if (i >= d.exercises.length) return false;
  final field = m[2];
  if (field == null) return false;
  if (m[3] == null) {
    return const {
      'exerciseId',
      'supersetGroup',
      'sets',
      'restSeconds',
      'coachNotes',
    }.contains(field);
  }
  return field == 'sets' &&
      int.parse(m[3]!) < d.exercises[i].sets.length &&
      const {'setType', 'reps', 'weightKg', 'rpe'}.contains(m[4]);
}
