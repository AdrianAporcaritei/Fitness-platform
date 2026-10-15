import '../../../../core/api/generated/export.dart';
import '../../../../core/l10n/app_localizations.dart';

/// Localized names of the muscle groups and equipment.
String muscleGroupLabel(AppLocalizations l, MuscleGroup m) => switch (m) {
  MuscleGroup.chest => l.muscle_CHEST,
  MuscleGroup.back => l.muscle_BACK,
  MuscleGroup.shoulders => l.muscle_SHOULDERS,
  MuscleGroup.biceps => l.muscle_BICEPS,
  MuscleGroup.triceps => l.muscle_TRICEPS,
  MuscleGroup.forearms => l.muscle_FOREARMS,
  MuscleGroup.abs => l.muscle_ABS,
  MuscleGroup.obliques => l.muscle_OBLIQUES,
  MuscleGroup.glutes => l.muscle_GLUTES,
  MuscleGroup.quadriceps => l.muscle_QUADRICEPS,
  MuscleGroup.hamstrings => l.muscle_HAMSTRINGS,
  MuscleGroup.calves => l.muscle_CALVES,
  MuscleGroup.adductors => l.muscle_ADDUCTORS,
  MuscleGroup.abductors => l.muscle_ABDUCTORS,
  MuscleGroup.fullBody => l.muscle_FULL_BODY,
  MuscleGroup.$unknown => l.exerciseValueUnknown,
};

String equipmentLabel(AppLocalizations l, Equipment e) => switch (e) {
  Equipment.barbell => l.equipment_BARBELL,
  Equipment.dumbbell => l.equipment_DUMBBELL,
  Equipment.kettlebell => l.equipment_KETTLEBELL,
  Equipment.machine => l.equipment_MACHINE,
  Equipment.cable => l.equipment_CABLE,
  Equipment.bodyweight => l.equipment_BODYWEIGHT,
  Equipment.band => l.equipment_BAND,
  Equipment.smithMachine => l.equipment_SMITH_MACHINE,
  Equipment.ezBar => l.equipment_EZ_BAR,
  Equipment.other => l.equipment_OTHER,
  Equipment.$unknown => l.exerciseValueUnknown,
};
