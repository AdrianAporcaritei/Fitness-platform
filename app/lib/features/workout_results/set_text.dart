import '../../core/l10n/app_localizations.dart';

/// A number without a trailing ".0": 60 → "60", 62.5 → "62.5".
String numText(num v) =>
    v == v.truncate() ? v.truncate().toString() : v.toString();

/// One set as text: "8 × 60 kg · RPE 8"; without a weight "8 reps".
String setValuesText(AppLocalizations l, int reps, num? weightKg, num? rpe) {
  final base = weightKg == null
      ? '$reps ${l.workoutReps.toLowerCase()}'
      : '$reps × ${numText(weightKg)} ${l.workoutWeight}';
  return rpe == null ? base : '$base · ${l.workoutRpe} ${numText(rpe)}';
}
