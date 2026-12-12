import 'package:intl/intl.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';

enum OnTarget { onTarget, off, none }

/// Eaten kcal within ±10 % of the target (inclusive); [OnTarget.none] without
/// a target.
OnTarget onTarget(num eaten, num? target) {
  if (target == null || target <= 0) return OnTarget.none;
  return (eaten - target).abs() <= target * 0.1
      ? OnTarget.onTarget
      : OnTarget.off;
}

String _oneDecimal(num n, String locale) =>
    (NumberFormat.decimalPattern(locale)..maximumFractionDigits = 1).format(n);

/// "Back squat · 4 × 6 · 90 kg", "Plank · 3 × 12" or "Deadlift · 4 sets".
String exerciseLineText(ExerciseLine line, AppLocalizations l) {
  final reps = line.reps;
  if (reps == null) return '${line.name} · ${l.overviewSets(line.sets)}';
  final base = '${line.name} · ${l.overviewSetsReps(line.sets, reps)}';
  final kg = line.kg;
  return kg == null ? base : '$base · ${_oneDecimal(kg, l.localeName)} kg';
}

/// "−1.6 kg since 9 Nov" (real minus sign); the caller hides it when
/// `changeKg` or `comparedOn` is null.
String weightChangeText(OverviewWeight w, AppLocalizations l) {
  final change = w.changeKg!;
  final rounded = (change * 10).round() / 10;
  final sign = rounded < 0 ? '−' : (rounded > 0 ? '+' : '');
  return l.overviewWeightChange(
    '$sign${_oneDecimal(rounded.abs(), l.localeName)}',
    DateFormat.MMMd(l.localeName).format(w.comparedOn!),
  );
}
