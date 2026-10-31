import '../../../../core/api/generated/export.dart';
import '../../../../core/l10n/app_localizations.dart';

/// Localized name of a set type.
String setTypeLabel(AppLocalizations l, SetType t) => switch (t) {
  SetType.warmup => l.setType_WARMUP,
  SetType.working => l.setType_WORKING,
  SetType.drop => l.setType_DROP,
  SetType.failure => l.setType_FAILURE,
  SetType.$unknown => l.exerciseValueUnknown,
};
