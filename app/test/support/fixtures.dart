Map<String, dynamic> userJson({
  String id = '11111111-1111-1111-1111-111111111111',
  String role = 'CLIENT',
  String status = 'PENDING',
  String locale = 'en',
  String email = 'ana@example.ro',
  String firstName = 'Ana',
  bool consentRequired = false,
  String? avatar,
  String? pendingEmail,
}) => {
  'avatar': avatar,
  'pendingEmail': pendingEmail,
  'id': id,
  'email': email,
  'role': role,
  'status': status,
  'firstName': firstName,
  'lastName': 'Popescu',
  'locale': locale,
  'timezone': 'Europe/Bucharest',
  'consentRequired': consentRequired,
};

Map<String, dynamic> tokenJson({
  Map<String, dynamic>? user,
  String access = 'access-1',
  String refresh = 'refresh-1',
  Duration accessValidFor = const Duration(minutes: 15),
  DateTime? now,
}) {
  final base = (now ?? DateTime.now()).toUtc();
  return {
    'accessToken': access,
    'accessTokenExpiresAt': base.add(accessValidFor).toIso8601String(),
    'refreshToken': refresh,
    'refreshTokenExpiresAt': base
        .add(const Duration(days: 30))
        .toIso8601String(),
    'user': user ?? userJson(),
  };
}

Map<String, dynamic> clientItemJson({
  String id = '22222222-2222-2222-2222-222222222222',
  String? name = 'Maria Pavel',
  String? email = 'maria@example.ro',
  String status = 'ACTIVE',
  String? invitedAt = '2026-10-01T09:00:00Z',
  String? invitationExpiresAt,
  bool invitationExpired = false,
  String? avatar,
}) => {
  'avatar': avatar,
  'id': id,
  'name': name,
  'email': email,
  'status': status,
  'invitedAt': invitedAt,
  'invitationExpiresAt': invitationExpiresAt,
  'invitationExpired': invitationExpired,
};

Map<String, dynamic> clientPageJson({
  List<Map<String, dynamic>> items = const [],
  int page = 0,
  int size = 20,
  int? totalItems,
}) {
  final total = totalItems ?? items.length;
  return {
    'items': items,
    'page': page,
    'size': size,
    'totalItems': total,
    'totalPages': (total + size - 1) ~/ size,
  };
}

Map<String, dynamic> clientSummaryJson({
  String id = 'c1',
  String firstName = 'Andrei',
  String lastName = 'Popescu',
  String email = 'andrei@example.ro',
  String? relationshipStatus = 'ACTIVE',
  bool canWrite = true,
  String? avatar,
}) => {
  'avatar': avatar,
  'id': id,
  'firstName': firstName,
  'lastName': lastName,
  'email': email,
  'relationshipStatus': relationshipStatus,
  'canWrite': canWrite,
};

Map<String, dynamic> clientProfileJson({
  String birthDate = '1990-05-10',
  String sex = 'MALE',
  num heightCm = 172.5,
  String activityLevel = 'MODERATE',
  String bmrFormula = 'MIFFLIN_ST_JEOR',
  String? dietaryPreference,
}) => {
  'birthDate': birthDate,
  'sex': sex,
  'heightCm': heightCm,
  'activityLevel': activityLevel,
  'bmrFormula': bmrFormula,
  'dietaryPreference': dietaryPreference,
  'updatedAt': '2026-10-10T10:00:00Z',
};

Map<String, dynamic> authorJson({
  String id = 'u1',
  String firstName = 'Ana',
  String lastName = 'Pop',
  String role = 'COACH',
  String? avatar,
}) => {
  'id': id,
  'firstName': firstName,
  'lastName': lastName,
  'role': role,
  'avatar': avatar,
};

Map<String, dynamic> healthNoteJson({
  String id = 'n1',
  String type = 'INJURY',
  String description = 'Left knee pain',
  String? sinceDate = '2026-03-01',
  bool active = true,
  Object? createdBy = const _Default(),
  bool canEdit = true,
  bool canChangeStatus = true,
}) => {
  'id': id,
  'type': type,
  'description': description,
  'sinceDate': sinceDate,
  'active': active,
  'createdBy': createdBy is _Default ? authorJson() : createdBy,
  'createdAt': '2026-10-01T10:00:00Z',
  'updatedAt': '2026-10-01T10:00:00Z',
  'canEdit': canEdit,
  'canChangeStatus': canChangeStatus,
};

Map<String, dynamic> goalJson({
  String id = 'g1',
  String type = 'WEIGHT_LOSS',
  String? description,
  num? startValue = 80,
  num? targetValue = 72,
  String? unit = 'KG',
  String? targetDate,
  String status = 'ACTIVE',
  Object? setBy = const _Default(),
  bool canEdit = true,
  bool canChangeStatus = true,
}) => {
  'id': id,
  'type': type,
  'description': description,
  'startValue': startValue,
  'targetValue': targetValue,
  'unit': unit,
  'targetDate': targetDate,
  'status': status,
  'setBy': setBy is _Default ? authorJson() : setBy,
  'createdAt': '2026-10-01T10:00:00Z',
  'updatedAt': '2026-10-01T10:00:00Z',
  'closedAt': null,
  'canEdit': canEdit,
  'canChangeStatus': canChangeStatus,
};

Map<String, dynamic> measurementJson({
  String id = 'm1',
  String measuredOn = '2026-11-02',
  double? weightKg = 72.4,
  double? bodyFatPct,
  double? fatMassKg,
  double? musclePct,
  double? muscleMassKg,
  double? waistCm,
  double? hipsCm,
  double? chestCm,
  double? armCm,
  double? thighCm,
  String? notes,
  Object? recordedBy = const _Default(),
  String createdAt = '2026-11-02T08:00:00Z',
  bool canEdit = true,
}) => {
  'id': id,
  'measuredOn': measuredOn,
  'weightKg': weightKg,
  'bodyFatPct': bodyFatPct,
  'fatMassKg': fatMassKg,
  'musclePct': musclePct,
  'muscleMassKg': muscleMassKg,
  'waistCm': waistCm,
  'hipsCm': hipsCm,
  'chestCm': chestCm,
  'armCm': armCm,
  'thighCm': thighCm,
  'notes': notes,
  'recordedBy': recordedBy is _Default ? authorJson() : recordedBy,
  'createdAt': createdAt,
  'updatedAt': createdAt,
  'canEdit': canEdit,
};

Map<String, dynamic> measurementListJson(List<Map<String, dynamic>> items) => {
  'items': items,
};

/// Marks "argument not given" so an explicit null can be passed.
class _Default {
  const _Default();
}

Map<String, dynamic> exerciseJson({
  String id = 'e1',
  String name = 'Back Squat',
  String primary = 'QUADRICEPS',
  List<String> secondary = const ['GLUTES'],
  String? equipment = 'BARBELL',
  String instructions = 'Stand tall.\nSquat down.',
  String scope = 'GLOBAL',
  bool deleted = false,
}) => {
  'id': id,
  'name': name,
  'primaryMuscleGroup': primary,
  'secondaryMuscleGroups': secondary,
  'equipment': equipment,
  'instructions': instructions,
  'scope': scope,
  'deleted': deleted,
  'videoUrl': null,
};

Map<String, dynamic> exerciseItemJson({
  String id = 'e1',
  String name = 'Back Squat',
  String primary = 'QUADRICEPS',
  List<String> secondary = const ['GLUTES'],
  String? equipment = 'BARBELL',
  String scope = 'GLOBAL',
}) => {
  'id': id,
  'name': name,
  'primaryMuscleGroup': primary,
  'secondaryMuscleGroups': secondary,
  'equipment': equipment,
  'scope': scope,
};

Map<String, dynamic> exercisePageJson({
  List<Map<String, dynamic>> items = const [],
  int page = 0,
  int size = 20,
  int? totalItems,
}) => clientPageJson(
  items: items,
  page: page,
  size: size,
  totalItems: totalItems,
);

Map<String, dynamic> foodJson({
  String id = 'f1',
  String name = 'Oats',
  double kcal100g = 389,
  double protein100g = 16.9,
  double carbs100g = 66.3,
  double fat100g = 6.9,
  double? fibre100g = 10.6,
  String? portionName,
  double? portionG,
  String owner = 'OWN',
}) => {
  'id': id,
  'name': name,
  'kcal100g': kcal100g,
  'protein100g': protein100g,
  'carbs100g': carbs100g,
  'fat100g': fat100g,
  'fibre100g': fibre100g,
  'portionName': portionName,
  'portionG': portionG,
  'owner': owner,
  'createdAt': '2026-11-02T08:00:00Z',
  'updatedAt': '2026-11-02T08:00:00Z',
};

Map<String, dynamic> foodPageJson(
  List<Map<String, dynamic>> items, {
  int page = 0,
  int totalPages = 1,
}) => {
  'items': items,
  'page': page,
  'size': 20,
  'totalItems': items.length,
  'totalPages': totalPages,
};

Map<String, dynamic> recipeIngredientJson({
  String id = 'ri1',
  String foodId = 'f1',
  String foodName = 'Oats',
  String foodOwner = 'OWN',
  bool foodDeleted = false,
  String? portionName,
  double? portionG,
  double quantityG = 80,
  double? portionCount,
  double kcal = 311.2,
  double proteinG = 13.5,
  double carbsG = 53,
  double fatG = 5.5,
  double fibreG = 8.5,
}) => {
  'id': id,
  'foodId': foodId,
  'foodName': foodName,
  'foodOwner': foodOwner,
  'foodDeleted': foodDeleted,
  'portionName': portionName,
  'portionG': portionG,
  'quantityG': quantityG,
  'portionCount': portionCount,
  'kcal': kcal,
  'proteinG': proteinG,
  'carbsG': carbsG,
  'fatG': fatG,
  'fibreG': fibreG,
};

Map<String, dynamic> recipeJson({
  String id = 'r1',
  String title = 'Overnight oats',
  int servings = 2,
  String visibility = 'PRIVATE',
  List<Map<String, dynamic>>? ingredients,
  double kcal = 155.6,
  double proteinG = 6.8,
  double carbsG = 26.5,
  double fatG = 2.8,
  double fibreG = 4.3,
}) => {
  'id': id,
  'title': title,
  'language': 'en',
  'description': null,
  'instructions': null,
  'servings': servings,
  'prepMinutes': null,
  'cookMinutes': null,
  'visibility': visibility,
  'kcal': kcal,
  'proteinG': proteinG,
  'carbsG': carbsG,
  'fatG': fatG,
  'fibreG': fibreG,
  'ingredients': ingredients ?? [recipeIngredientJson()],
  'createdAt': '2026-11-02T08:00:00Z',
  'updatedAt': '2026-11-02T08:00:00Z',
};

Map<String, dynamic> recipeSummaryJson({
  String id = 'r1',
  String title = 'Overnight oats',
  int servings = 2,
  String visibility = 'PRIVATE',
  double kcal = 155.6,
  double proteinG = 6.8,
  double carbsG = 26.5,
  double fatG = 2.8,
  double fibreG = 4.3,
}) => {
  'id': id,
  'title': title,
  'servings': servings,
  'visibility': visibility,
  'kcal': kcal,
  'proteinG': proteinG,
  'carbsG': carbsG,
  'fatG': fatG,
  'fibreG': fibreG,
  'updatedAt': '2026-11-02T08:00:00Z',
};

Map<String, dynamic> recipePageJson(
  List<Map<String, dynamic>> items, {
  int page = 0,
  int totalPages = 1,
}) => {
  'items': items,
  'page': page,
  'size': 20,
  'totalItems': items.length,
  'totalPages': totalPages,
};

Map<String, dynamic> nutrientsJson({
  double kcal = 0,
  double proteinG = 0,
  double carbsG = 0,
  double fatG = 0,
  double fibreG = 0,
}) => {
  'kcal': kcal,
  'proteinG': proteinG,
  'carbsG': carbsG,
  'fatG': fatG,
  'fibreG': fibreG,
};

Map<String, dynamic> mealItemJson({
  String id = 'mi1',
  String kind = 'FOOD',
  String? foodId = 'f1',
  String? foodName = 'Oats',
  double? quantityG = 80,
  String? portionName,
  double? portionCount,
  String foodOwner = 'OWN',
  bool foodDeleted = false,
  bool recipeDeleted = false,
  String? recipeId,
  String? recipeTitle,
  double? servings,
  Map<String, dynamic>? nutrients,
  List<Map<String, dynamic>> ingredients = const [],
}) {
  final isFood = kind == 'FOOD';
  return {
    'id': id,
    'kind': kind,
    'foodId': isFood ? foodId : null,
    'foodName': isFood ? foodName : null,
    'foodOwner': isFood ? foodOwner : null,
    'foodDeleted': isFood ? foodDeleted : null,
    'portionName': isFood ? portionName : null,
    'portionG': null,
    'quantityG': isFood ? quantityG : null,
    'portionCount': isFood ? portionCount : null,
    'recipeId': isFood ? null : recipeId,
    'recipeTitle': isFood ? null : recipeTitle,
    'recipeDeleted': isFood ? null : recipeDeleted,
    'servings': isFood ? null : servings,
    'originalQuantityG': isFood ? quantityG : null,
    'originalPortionCount': isFood ? portionCount : null,
    'originalServings': isFood ? null : servings,
    'addedByClient': false,
    'removed': false,
    'nutrients': nutrients ?? nutrientsJson(),
    'ingredients': ingredients,
  };
}

Map<String, dynamic> mealJson({
  String id = 'm1',
  String mealType = 'BREAKFAST',
  String? name,
  String? timeOfDay,
  String? eatenAt,
  List<Map<String, dynamic>>? items,
  Map<String, dynamic>? totals,
}) => {
  'id': id,
  'mealType': mealType,
  'name': name,
  'timeOfDay': timeOfDay,
  'eatenAt': eatenAt,
  'items': items ?? [mealItemJson()],
  'totals': totals ?? nutrientsJson(),
};

Map<String, dynamic> mealPlanDayJson({
  int dayIndex = 0,
  String? notes,
  List<Map<String, dynamic>> meals = const [],
  Map<String, dynamic>? totals,
}) => {
  'dayIndex': dayIndex,
  'notes': notes,
  'meals': meals,
  'totals': totals ?? nutrientsJson(),
};

Map<String, dynamic> mealPlanJson({
  String id = 'mp1',
  String name = 'Cut 2000',
  String? description,
  int cycleDays = 1,
  List<Map<String, dynamic>>? days,
}) => {
  'id': id,
  'name': name,
  'description': description,
  'cycleDays': cycleDays,
  'days':
      days ??
      [for (var i = 0; i < cycleDays; i++) mealPlanDayJson(dayIndex: i)],
  'createdAt': '2026-11-02T08:00:00Z',
  'updatedAt': '2026-11-02T08:00:00Z',
};

Map<String, dynamic> mealPlanSummaryJson({
  String id = 'mp1',
  String name = 'Cut 2000',
  String? description,
  int cycleDays = 1,
}) => {
  'id': id,
  'name': name,
  'description': description,
  'cycleDays': cycleDays,
  'updatedAt': '2026-11-02T08:00:00Z',
};

Map<String, dynamic> mealPlanPageJson(
  List<Map<String, dynamic>> items, {
  int page = 0,
  int totalPages = 1,
}) => {
  'items': items,
  'page': page,
  'size': 20,
  'totalItems': items.length,
  'totalPages': totalPages,
};

Map<String, dynamic> workoutSetJson({
  String setType = 'WORKING',
  int reps = 8,
  num? weightKg = 60,
  num? rpe,
  int? actualReps,
  num? actualWeightKg,
  num? actualRpe,
  String? completedAt,
}) => {
  'setType': setType,
  'reps': reps,
  'weightKg': weightKg,
  'rpe': rpe,
  'actualReps': actualReps,
  'actualWeightKg': actualWeightKg,
  'actualRpe': actualRpe,
  'completedAt': completedAt,
};

Map<String, dynamic> workoutExerciseJson({
  String exerciseId = 'e1',
  String name = 'Back Squat',
  String primary = 'QUADRICEPS',
  String? equipment = 'BARBELL',
  String scope = 'GLOBAL',
  bool deleted = false,
  int? supersetGroup,
  int? restSeconds = 90,
  String? coachNotes,
  List<Map<String, dynamic>>? sets,
}) => {
  'exerciseId': exerciseId,
  'name': name,
  'primaryMuscleGroup': primary,
  'equipment': equipment,
  'scope': scope,
  'deleted': deleted,
  'supersetGroup': supersetGroup,
  'restSeconds': restSeconds,
  'coachNotes': coachNotes,
  'sets': sets ?? [workoutSetJson()],
};

Map<String, dynamic> workoutJson({
  String id = 'w1',
  String name = 'Push day',
  String? description,
  List<Map<String, dynamic>>? exercises,
  String createdAt = '2026-10-20T09:00:00Z',
  String updatedAt = '2026-10-20T09:00:00Z',
}) => {
  'id': id,
  'name': name,
  'description': description,
  'exercises': exercises ?? [workoutExerciseJson()],
  'createdAt': createdAt,
  'updatedAt': updatedAt,
};

Map<String, dynamic> workoutItemJson({
  String id = 'w1',
  String name = 'Push day',
  int exerciseCount = 5,
  String updatedAt = '2026-10-20T09:00:00Z',
}) => {
  'id': id,
  'name': name,
  'exerciseCount': exerciseCount,
  'updatedAt': updatedAt,
};

Map<String, dynamic> workoutPageJson({
  List<Map<String, dynamic>> items = const [],
  int page = 0,
  int size = 20,
  int? totalItems,
}) => clientPageJson(
  items: items,
  page: page,
  size: size,
  totalItems: totalItems,
);

Map<String, dynamic> calendarEntryJson({
  String id = 's1',
  String date = '2026-11-04',
  String? startTime,
  int? durationMinutes,
  String workoutName = 'Push day',
  String clientId = 'c1',
  String clientFirstName = 'Ana',
  String clientLastName = 'Pop',
  String status = 'PLANNED',
  String relationshipStatus = 'ACTIVE',
  String? planId,
  String? planName,
  int? dayIndex,
  bool missed = false,
  int? rating,
}) => {
  'id': id,
  'date': date,
  'startTime': startTime,
  'durationMinutes': durationMinutes,
  'workoutName': workoutName,
  'clientId': clientId,
  'clientFirstName': clientFirstName,
  'clientLastName': clientLastName,
  'status': status,
  'relationshipStatus': relationshipStatus,
  'planId': planId,
  'planName': planName,
  'dayIndex': dayIndex,
  'missed': missed,
  'rating': rating,
};

Map<String, dynamic> scheduledWorkoutJson({
  String id = 's1',
  String name = 'Push day',
  String? description,
  List<Map<String, dynamic>>? exercises,
  String createdAt = '2026-10-20T09:00:00Z',
  String updatedAt = '2026-10-20T09:00:00Z',
  String clientId = 'c1',
  String clientFirstName = 'Ana',
  String clientLastName = 'Pop',
  String scheduledDate = '2026-11-04',
  String? startTime,
  int? durationMinutes,
  String clientTimezone = 'Europe/Bucharest',
  String status = 'PLANNED',
  String relationshipStatus = 'ACTIVE',
  String? planId,
  String? planName,
  int? dayIndex,
  String? startedAt,
  String? completedAt,
  String? clientNotes,
  int? perceivedExertion,
  int? rating,
  bool missed = false,
}) => {
  ...workoutJson(
    id: id,
    name: name,
    description: description,
    exercises: exercises,
    createdAt: createdAt,
    updatedAt: updatedAt,
  ),
  'clientId': clientId,
  'clientFirstName': clientFirstName,
  'clientLastName': clientLastName,
  'scheduledDate': scheduledDate,
  'startTime': startTime,
  'durationMinutes': durationMinutes,
  'clientTimezone': clientTimezone,
  'status': status,
  'relationshipStatus': relationshipStatus,
  'planId': planId,
  'planName': planName,
  'dayIndex': dayIndex,
  'startedAt': startedAt,
  'completedAt': completedAt,
  'clientNotes': clientNotes,
  'perceivedExertion': perceivedExertion,
  'rating': rating,
  'missed': missed,
};

Map<String, dynamic> planWorkoutSummaryJson({
  String id = 'pw1',
  String name = 'Push day',
  int dayIndex = 0,
  int exerciseCount = 1,
  String? scheduledDate,
  String status = 'PLANNED',
  bool missed = false,
  int? rating,
}) => {
  'id': id,
  'name': name,
  'dayIndex': dayIndex,
  'exerciseCount': exerciseCount,
  'scheduledDate': scheduledDate,
  'status': status,
  'missed': missed,
  'rating': rating,
};

Map<String, dynamic> workoutPlanJson({
  String id = 'p1',
  String name = 'Strength block',
  String? description,
  int weeks = 1,
  List<Map<String, dynamic>> workouts = const [],
  String createdAt = '2026-10-20T09:00:00Z',
  String updatedAt = '2026-10-20T09:00:00Z',
  String? clientId,
  String? clientFirstName,
  String? clientLastName,
  String? startDate,
  String? endDate,
  String? status,
  String? sourceTemplateId,
  String? relationshipStatus,
}) => {
  'id': id,
  'name': name,
  'description': description,
  'weeks': weeks,
  'createdAt': createdAt,
  'updatedAt': updatedAt,
  'workouts': workouts,
  'clientId': clientId,
  'clientFirstName': clientFirstName,
  'clientLastName': clientLastName,
  'startDate': startDate,
  'endDate': endDate,
  'status': status,
  'sourceTemplateId': sourceTemplateId,
  'relationshipStatus': relationshipStatus,
};

Map<String, dynamic> workoutPlanSummaryJson({
  String id = 'p1',
  String name = 'Strength block',
  String? description,
  int weeks = 1,
  int workoutCount = 0,
  String updatedAt = '2026-10-20T09:00:00Z',
  String? clientId,
  String? clientFirstName,
  String? clientLastName,
  String? startDate,
  String? endDate,
  String? status,
  String? sourceTemplateId,
  String? relationshipStatus,
}) => {
  'id': id,
  'name': name,
  'description': description,
  'weeks': weeks,
  'workoutCount': workoutCount,
  'updatedAt': updatedAt,
  'clientId': clientId,
  'clientFirstName': clientFirstName,
  'clientLastName': clientLastName,
  'startDate': startDate,
  'endDate': endDate,
  'status': status,
  'sourceTemplateId': sourceTemplateId,
  'relationshipStatus': relationshipStatus,
};

Map<String, dynamic> workoutPlanPageJson({
  List<Map<String, dynamic>> items = const [],
  int page = 0,
  int size = 20,
  int? totalItems,
}) => clientPageJson(
  items: items,
  page: page,
  size: size,
  totalItems: totalItems,
);

Map<String, dynamic> planWorkoutJson({
  String id = 'pw1',
  String name = 'Push day',
  String? description,
  List<Map<String, dynamic>>? exercises,
  String createdAt = '2026-10-20T09:00:00Z',
  String updatedAt = '2026-10-20T09:00:00Z',
  String planId = 'p1',
  String planName = 'Strength block',
  int dayIndex = 0,
  String status = 'PLANNED',
  String? startedAt,
  String? completedAt,
  String? clientNotes,
  int? perceivedExertion,
  int? rating,
  bool missed = false,
}) => {
  ...workoutJson(
    id: id,
    name: name,
    description: description,
    exercises: exercises,
    createdAt: createdAt,
    updatedAt: updatedAt,
  ),
  'planId': planId,
  'planName': planName,
  'dayIndex': dayIndex,
  'status': status,
  'startedAt': startedAt,
  'completedAt': completedAt,
  'clientNotes': clientNotes,
  'perceivedExertion': perceivedExertion,
  'rating': rating,
  'missed': missed,
};

Map<String, dynamic> clientWorkoutSummaryJson({
  String id = 'w1',
  String name = 'Push day',
  String scheduledDate = '2026-11-04',
  String? startTime,
  int? durationMinutes,
  String status = 'PLANNED',
  bool missed = false,
  String? planName,
  int exerciseCount = 1,
  int setCount = 2,
  int doneSetCount = 0,
  int? perceivedExertion,
  int? rating,
}) => {
  'id': id,
  'name': name,
  'scheduledDate': scheduledDate,
  'startTime': startTime,
  'durationMinutes': durationMinutes,
  'status': status,
  'missed': missed,
  'planName': planName,
  'exerciseCount': exerciseCount,
  'setCount': setCount,
  'doneSetCount': doneSetCount,
  'perceivedExertion': perceivedExertion,
  'rating': rating,
};

Map<String, dynamic> clientTodayJson({
  Map<String, dynamic>? inProgress,
  List<Map<String, dynamic>>? today,
  List<Map<String, dynamic>> missed = const [],
  bool canAct = true,
}) => {
  'inProgress': inProgress,
  'today': today ?? [clientWorkoutSummaryJson()],
  'missed': missed,
  'canAct': canAct,
};

Map<String, dynamic> clientWorkoutPageJson({
  List<Map<String, dynamic>>? items,
  int page = 0,
  int size = 20,
  int? totalItems,
  int totalPages = 1,
}) {
  final list = items ?? [clientWorkoutSummaryJson()];
  return {
    'items': list,
    'page': page,
    'size': size,
    'totalItems': totalItems ?? list.length,
    'totalPages': totalPages,
  };
}

Map<String, dynamic> clientWorkoutSetJson({
  String id = 'set1',
  int setNumber = 1,
  String setType = 'WORKING',
  int plannedReps = 8,
  num? plannedWeightKg = 60,
  num? plannedRpe,
  bool done = false,
  int? actualReps,
  num? actualWeightKg,
  num? actualRpe,
  String? completedAt,
}) => {
  'id': id,
  'setNumber': setNumber,
  'setType': setType,
  'plannedReps': plannedReps,
  'plannedWeightKg': plannedWeightKg,
  'plannedRpe': plannedRpe,
  'done': done,
  'actualReps': actualReps,
  'actualWeightKg': actualWeightKg,
  'actualRpe': actualRpe,
  'completedAt': completedAt,
};

Map<String, dynamic> clientWorkoutExerciseJson({
  String id = 'we1',
  String exerciseId = 'e1',
  String exerciseName = 'Back Squat',
  int position = 0,
  int? supersetGroup,
  int? restSeconds = 90,
  String? coachNotes,
  Map<String, dynamic>? lastTime,
  List<Map<String, dynamic>>? sets,
}) => {
  'id': id,
  'exerciseId': exerciseId,
  'exerciseName': exerciseName,
  'position': position,
  'supersetGroup': supersetGroup,
  'restSeconds': restSeconds,
  'coachNotes': coachNotes,
  'lastTime': lastTime,
  'sets':
      sets ??
      [
        clientWorkoutSetJson(id: 'set1', setNumber: 1),
        clientWorkoutSetJson(id: 'set2', setNumber: 2),
      ],
};

Map<String, dynamic> clientWorkoutJson({
  String id = 'w1',
  String name = 'Push day',
  String? description,
  String scheduledDate = '2026-11-04',
  String? startTime,
  int? durationMinutes,
  String status = 'PLANNED',
  bool missed = false,
  String? planName,
  int doneSetCount = 0,
  int? perceivedExertion,
  int? rating,
  String? startedAt,
  String? completedAt,
  String? clientNotes,
  bool canAct = true,
  List<Map<String, dynamic>>? exercises,
}) {
  final list = exercises ?? [clientWorkoutExerciseJson()];
  final setCount = list.fold<int>(
    0,
    (n, e) => n + (e['sets'] as List<dynamic>).length,
  );
  return {
    ...clientWorkoutSummaryJson(
      id: id,
      name: name,
      scheduledDate: scheduledDate,
      startTime: startTime,
      durationMinutes: durationMinutes,
      status: status,
      missed: missed,
      planName: planName,
      exerciseCount: list.length,
      setCount: setCount,
      doneSetCount: doneSetCount,
      perceivedExertion: perceivedExertion,
      rating: rating,
    ),
    'description': description,
    'startedAt': startedAt,
    'completedAt': completedAt,
    'clientNotes': clientNotes,
    'canAct': canAct,
    'exercises': list,
  };
}

Map<String, dynamic> nutritionCalculationJson({
  int kcal = 2100,
  num proteinG = 150,
  num carbsG = 200,
  num fatG = 70,
}) => {
  'formula': 'MIFFLIN_ST_JEOR',
  'inputs': {
    'weightKg': 72.4,
    'weightMeasuredOn': '2026-11-02',
    'heightCm': 172.5,
    'ageYears': 36,
    'sex': 'MALE',
    'activityLevel': 'MODERATE',
    'adjustmentPct': 0,
    'proteinGPerKg': 1.8,
    'fatGPerKg': 0.8,
  },
  'bmr': 1650.5,
  'tdee': 2557.8,
  'adjustmentKcal': 0,
  'kcal': kcal,
  'proteinG': proteinG,
  'carbsG': carbsG,
  'fatG': fatG,
};

Map<String, dynamic> nutritionTargetJson({
  String id = 't1',
  String validFrom = '2026-11-22',
  String? validTo,
  int kcal = 2100,
  num proteinG = 150,
  num carbsG = 200,
  num fatG = 70,
  String origin = 'CALCULATED',
}) => {
  'id': id,
  'validFrom': validFrom,
  'validTo': validTo,
  'kcal': kcal,
  'proteinG': proteinG,
  'carbsG': carbsG,
  'fatG': fatG,
  'origin': origin,
  'setBy': {
    'id': '11111111-1111-1111-1111-111111111111',
    'firstName': 'Ana',
    'lastName': 'Popescu',
    'role': 'COACH',
  },
  'createdAt': '${validFrom}T08:00:00Z',
  'calculation': origin == 'CALCULATED' ? nutritionCalculationJson() : null,
};

Map<String, dynamic> diaryEntryJson({
  String id = 'e1',
  String mealType = 'SNACK',
  String kind = 'FOOD',
  String? foodId = 'f1',
  String? recipeId,
  String name = 'Apple',
  num? quantityG = 150,
  num? portionCount,
  num? servings,
  Map<String, dynamic>? nutrients,
  bool editable = true,
  String loggedAt = '2026-12-02T10:00:00Z',
}) => {
  'id': id,
  'mealType': mealType,
  'kind': kind,
  'foodId': foodId,
  'recipeId': recipeId,
  'name': name,
  'quantityG': quantityG,
  'portionCount': portionCount,
  'servings': servings,
  'nutrients': nutrients ?? nutrientsJson(),
  'editable': editable,
  'loggedAt': loggedAt,
};

Map<String, dynamic> diaryDayJson({
  String date = '2026-12-02',
  String today = '2026-12-02',
  bool loggable = true,
  bool? mealsTickable,
  Map<String, dynamic>? mealDay,
  List<Map<String, dynamic>> extras = const [],
  String? notes,
  Map<String, dynamic>? eaten,
  Map<String, dynamic>? planned,
  Map<String, dynamic>? target,
}) => {
  'date': date,
  'today': today,
  'loggable': loggable,
  'mealsTickable': mealsTickable ?? (loggable && mealDay != null),
  'mealDay': mealDay,
  'extras': extras,
  'notes': notes,
  'totals': {'eaten': eaten ?? nutrientsJson(), 'planned': planned},
  'target': target,
};

/// A `ClientOverview` of 2026-12-09 (a Wednesday), the client's today.
/// [workouts] and [missed] are `ClientWorkoutSummary` JSONs; each is wrapped
/// with [exercises] lines. [mealName] names the one plan meal.
Map<String, dynamic> clientOverviewJson({
  Map<String, dynamic>? inProgress,
  List<Map<String, dynamic>>? workouts,
  List<Map<String, dynamic>> missed = const [],
  bool canAct = true,
  String date = '2026-12-09',
  String today = '2026-12-09',
  String mealName = 'Oat bowl',
  List<Map<String, dynamic>>? exercises,
}) {
  final lines =
      exercises ??
      [
        {'name': 'Back squat', 'sets': 4, 'reps': 6, 'kg': 90},
      ];
  Map<String, dynamic> wrap(Map<String, dynamic> w) => {
    'workout': w,
    'exercises': lines,
    'moreExercises': 0,
  };
  return {
    'date': date,
    'today': today,
    'weekStart': '2026-12-07',
    'canAct': canAct,
    'inProgress': inProgress,
    'day': {
      'eaten': {
        'kcal': 1200,
        'proteinG': 80,
        'carbsG': 120,
        'fatG': 40,
        'fibreG': 10,
      },
      'target': {'kcal': 2300, 'proteinG': 150, 'carbsG': 250, 'fatG': 70},
      'meals': [
        {
          'name': mealName,
          'mealType': 'BREAKFAST',
          'foods': ['Oats', 'Milk'],
          'moreFoods': 0,
          'kcal': 450,
          'eaten': true,
        },
      ],
      'extras': {'count': 0, 'kcal': 0},
      'workouts': [
        for (final w in workouts ?? [clientWorkoutSummaryJson()]) wrap(w),
      ],
      'missed': [for (final w in missed) wrap(w)],
    },
    'week': {
      'days': [
        for (var i = 0; i < 7; i++)
          {
            'date': '2026-12-${(7 + i).toString().padLeft(2, '0')}',
            'eatenKcal': i <= 2 ? 2000 : null,
            'targetKcal': 2300,
            'workoutCompleted': i == 0,
          },
      ],
      'workoutsCompleted': 1,
      'workoutsScheduled': 3,
      'next': null,
    },
    'weight': null,
  };
}

/// `GET /coach/dashboard`; the defaults are a coach with no clients yet.
Map<String, dynamic> coachDashboardJson({
  int active = 0,
  int paused = 0,
  int invited = 0,
  int workoutsCompleted = 0,
  int workoutsScheduled = 0,
  int foodLogged = 0,
  int foodWithTarget = 0,
  List<Map<String, dynamic>> today = const [],
  List<Map<String, dynamic>> attention = const [],
}) => {
  'clients': {'active': active, 'paused': paused, 'invited': invited},
  'week': {
    'workoutsCompleted': workoutsCompleted,
    'workoutsScheduled': workoutsScheduled,
  },
  'foodToday': {'logged': foodLogged, 'withTarget': foodWithTarget},
  'today': today,
  'attention': attention,
};

/// One row of the dashboard's Today list.
Map<String, dynamic> todayWorkoutJson({
  String clientId = 'c1',
  String clientName = 'Ana Pop',
  Map<String, dynamic>? workout,
  String? clientAvatar,
}) => {
  'clientAvatar': clientAvatar,
  'clientId': clientId,
  'clientName': clientName,
  'workout': workout ?? clientWorkoutSummaryJson(),
};

/// One row of the dashboard's Needs attention list.
Map<String, dynamic> attentionItemJson({
  String kind = 'CLIENT',
  String id = 'c1',
  String name = 'Ana Pop',
  List<Map<String, dynamic>>? reasons,
  String? avatar,
}) => {
  'avatar': avatar,
  'kind': kind,
  'id': id,
  'name': name,
  'reasons': reasons ?? [attentionReasonJson()],
};

Map<String, dynamic> attentionReasonJson({
  String type = 'MISSED_WORKOUTS',
  int? count = 2,
  int? ofDays,
  String? since,
}) => {'type': type, 'count': count, 'ofDays': ofDays, 'since': since};

Map<String, dynamic> weeklyReviewJson({
  String id = 'r1',
  String weekStart = '2026-12-07',
  int rating = 4,
  String message = 'Great week, keep the routine.',
  Object? coach,
  bool canEdit = true,
}) => {
  'id': id,
  'weekStart': weekStart,
  'rating': rating,
  'message': message,
  'coach': coach ?? authorJson(),
  'createdAt': '2026-12-14T10:00:00Z',
  'updatedAt': '2026-12-14T10:00:00Z',
  'canEdit': canEdit,
};

Map<String, dynamic> weeklyReviewPageJson({
  List<Map<String, dynamic>> items = const [],
  int page = 0,
  int size = 20,
  int? totalItems,
  int? totalPages,
  String currentWeekStart = '2026-12-14',
  String? firstWeekStart = '2026-11-02',
}) => {
  'items': items,
  'page': page,
  'size': size,
  'totalItems': totalItems ?? items.length,
  'totalPages': totalPages ?? (items.isEmpty ? 0 : 1),
  'currentWeekStart': currentWeekStart,
  'firstWeekStart': firstWeekStart,
};

Map<String, dynamic> nutritionDayReviewJson({
  String id = 'nr1',
  String day = '2026-11-18',
  String verdict = 'ON_TRACK',
  String? message = 'Good protein today.',
  Object? coach,
  bool canEdit = true,
}) => {
  'id': id,
  'day': day,
  'verdict': verdict,
  'message': message,
  'coach': coach ?? authorJson(),
  'createdAt': '2026-11-18T20:00:00Z',
  'updatedAt': '2026-11-18T20:00:00Z',
  'canEdit': canEdit,
};

Map<String, dynamic> nutritionDayReviewsJson({
  String date = '2026-11-18',
  List<Map<String, dynamic>> items = const [],
  bool canWrite = false,
}) => {'date': date, 'items': items, 'canWrite': canWrite};

Map<String, dynamic> messageJson({
  String id = 'm1',
  String senderId = 'u1',
  bool mine = false,
  String body = 'Hello',
  String sentAt = '2026-12-18T10:00:00Z',
  String? readAt,
}) => {
  'id': id,
  'senderId': senderId,
  'mine': mine,
  'body': body,
  'sentAt': sentAt,
  'readAt': readAt,
};

Map<String, dynamic> conversationJson({
  String id = 'conv1',
  String clientId = 'c1',
  Object? other,
  String status = 'ACTIVE',
  String? startedAt = '2026-10-01T09:00:00Z',
  String? endedAt,
  Map<String, dynamic>? lastMessage,
  int unreadCount = 0,
  bool canSend = true,
}) => {
  'id': id,
  'clientId': clientId,
  'other': other ?? authorJson(),
  'status': status,
  'startedAt': startedAt,
  'endedAt': endedAt,
  'lastMessage': lastMessage,
  'unreadCount': unreadCount,
  'canSend': canSend,
};

/// An `AppNotification` body (a completed workout unless told otherwise).
Map<String, Object?> notificationJson({
  String id = 'n1',
  String type = 'WORKOUT_COMPLETED',
  Map<String, Object?>? payload,
  String createdAt = '2026-10-11T10:00:00Z',
  String? readAt,
  bool available = true,
}) => {
  'id': id,
  'type': type,
  'payload': payload ?? {'workoutId': 'w1', 'workoutName': 'Legs'},
  'relatedUser': {'id': 'u2', 'firstName': 'Ion', 'lastName': 'Pop'},
  'createdAt': createdAt,
  'readAt': readAt,
  'available': available,
};

/// A `NotificationPage` body holding page [page] of [all].
Map<String, Object?> notificationPageJson(
  List<Map<String, Object?>> all, {
  int page = 0,
  int size = 20,
}) => {
  'items': all.skip(page * size).take(size).toList(),
  'page': page,
  'size': size,
  'totalItems': all.length,
  'totalPages': (all.length / size).ceil(),
};

/// A `Task` body, by the coach of [notificationJson].
Map<String, Object?> taskJson({
  String id = 't1',
  String title = 'Book a blood test',
  String? description,
  String? dueDate,
  String status = 'OPEN',
  bool overdue = false,
  String? completedAt,
  bool editable = true,
  Map<String, Object?>? coach,
}) => {
  'id': id,
  'title': title,
  'description': description,
  'dueDate': dueDate,
  'status': status,
  'overdue': overdue,
  'completedAt': completedAt,
  'createdAt': '2026-10-11T10:00:00Z',
  'coach':
      coach ??
      {'id': 'u2', 'firstName': 'Ion', 'lastName': 'Pop', 'role': 'COACH'},
  'editable': editable,
};

/// A `TaskPage` body holding page [page] of [all].
Map<String, Object?> taskPageJson(
  List<Map<String, Object?>> all, {
  int page = 0,
  int size = 20,
}) => {
  'items': all.skip(page * size).take(size).toList(),
  'page': page,
  'size': size,
  'totalItems': all.length,
  'totalPages': (all.length / size).ceil(),
};

/// A `MyCoachResponse` body (`GET /me/coach`).
Map<String, Object?> myCoachJson({String coachId = 'u2'}) => {
  'coachId': coachId,
  'firstName': 'Ion',
  'lastName': 'Pop',
  'specializations': <Object>[],
  'status': 'ACTIVE',
  'startedAt': '2026-10-01T09:00:00Z',
};

Map<String, dynamic> adminOverviewJson({
  int coaches = 3,
  int clients = 12,
  int signupsLast7Days = 2,
  int signupsLast30Days = 5,
  int pending = 4,
  int suspended = 1,
  bool coachSignupEnabled = true,
}) => {
  'coaches': coaches,
  'clients': clients,
  'signupsLast7Days': signupsLast7Days,
  'signupsLast30Days': signupsLast30Days,
  'pending': pending,
  'suspended': suspended,
  'coachSignupEnabled': coachSignupEnabled,
};

Map<String, dynamic> adminUserJson({
  String id = 'u1',
  String email = 'maria@example.ro',
  String firstName = 'Maria',
  String lastName = 'Pavel',
  String role = 'COACH',
  String status = 'ACTIVE',
  String locale = 'ro',
  String createdAt = '2026-10-01T09:00:00Z',
  String? emailVerifiedAt = '2026-10-01T10:00:00Z',
  String? lastActiveAt = '2026-10-10T08:00:00Z',
  int? clientCount = 2,
  Map<String, dynamic>? currentCoach,
}) => {
  'id': id,
  'email': email,
  'firstName': firstName,
  'lastName': lastName,
  'role': role,
  'status': status,
  'locale': locale,
  'createdAt': createdAt,
  'emailVerifiedAt': emailVerifiedAt,
  'lastActiveAt': lastActiveAt,
  'clientCount': clientCount,
  'currentCoach': currentCoach,
};

Map<String, dynamic> adminUserPageJson({
  List<Map<String, dynamic>> items = const [],
  int page = 0,
  int size = 20,
  int? totalItems,
}) {
  final total = totalItems ?? items.length;
  return {
    'items': items,
    'page': page,
    'size': size,
    'totalItems': total,
    'totalPages': (total / size).ceil(),
  };
}

Map<String, dynamic> adminCurrentCoachJson({
  String id = 'k1',
  String firstName = 'Ion',
  String lastName = 'Marin',
  String relationshipStatus = 'ACTIVE',
}) => {
  'id': id,
  'firstName': firstName,
  'lastName': lastName,
  'relationshipStatus': relationshipStatus,
};

Map<String, dynamic> twoFactorJson({
  bool enabled = true,
  int backupCodesLeft = 10,
}) => {'enabled': enabled, 'backupCodesLeft': enabled ? backupCodesLeft : 0};
