Map<String, dynamic> userJson({
  String role = 'CLIENT',
  String status = 'PENDING',
  String locale = 'en',
  String email = 'ana@example.ro',
  String firstName = 'Ana',
}) => {
  'id': '11111111-1111-1111-1111-111111111111',
  'email': email,
  'role': role,
  'status': status,
  'firstName': firstName,
  'lastName': 'Popescu',
  'locale': locale,
  'timezone': 'Europe/Bucharest',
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
}) => {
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
}) => {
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
}) => {'id': id, 'firstName': firstName, 'lastName': lastName, 'role': role};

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

Map<String, dynamic> workoutSetJson({
  String setType = 'WORKING',
  int reps = 8,
  num? weightKg = 60,
  num? rpe,
}) => {'setType': setType, 'reps': reps, 'weightKg': weightKg, 'rpe': rpe};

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
};

Map<String, dynamic> planWorkoutSummaryJson({
  String id = 'pw1',
  String name = 'Push day',
  int dayIndex = 0,
  int exerciseCount = 1,
  String? scheduledDate,
  String status = 'PLANNED',
}) => {
  'id': id,
  'name': name,
  'dayIndex': dayIndex,
  'exerciseCount': exerciseCount,
  'scheduledDate': scheduledDate,
  'status': status,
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
};
