# Workouts 3a – Exercise Library: Design

**Date:** 2026-10-15
**Status:** design approved section by section; written spec awaiting review
**Scope:** sub-slice 3a of slice 3 (Workouts, `docs/domain-model.md` §11). The coach's exercise library: a global English seed plus the coach's own exercises, with search, filters, create, edit, duplicate and soft delete. Backend + Flutter.
**Branch:** `feature/exercise-library`

---

## 1. Goal and success criteria

Slice 3 is split into three sub-slices, each with its own spec, plan and implementation:

| Sub-slice | Content |
|---|---|
| **3a Exercise library** (this spec) | global exercises, coach's own exercises, search/filter, create/edit/duplicate/soft delete |
| 3b Coach plans | template builder (workouts → exercises → sets), assign to client (deep copy), edit the client's copy, plan lifecycle, immutability |
| 3c Client workouts | client's plan and today's workout, logging actual sets, complete/skip with RPE and notes, star feedback, coach sees results |

Slice 2 (client profile, measurements, photos) is postponed; nothing in slice 3 depends on it.

The library is the source the coach picks from when planning (3b): the plan's exercise picker searches one list of global + own exercises through the endpoint defined here.

Done when:
1. A coach opens **Workouts → Exercises** and sees about 100 global exercises, searchable by name and filterable by muscle group, equipment and Global / Mine.
2. A coach can create, edit, duplicate (global or own) and delete their own exercises; global exercises are read-only.
3. A coach never sees another coach's exercises; CLIENT and ADMIN cannot use these endpoints.
4. Muscle group and equipment labels and all UI strings exist in English and Romanian; exercise names and instructions are shown as stored (the seed is English).
5. Backend tests (`./mvnw test`) and Flutter tests (`flutter test`) pass.
6. The user checks the running app (list, detail, form, RO language, phone width) and approves it.

## 2. Decisions

| # | Decision |
|---|---|
| E1 | Split slice 3 into 3a / 3b / 3c; start with 3a. |
| E2 | Global exercises: a curated starter set of about 100 exercises written for this project, shipped as a Flyway data migration. The list (§4) is reviewed by the user before the migration is written. |
| E3 | Global exercises are **English only**. `exercise_translation` is **not created** in this slice; translations (table, query join, data) come later as their own change. Answers `domain-model.md` §10 #5. |
| E4 | Muscle groups and equipment are **fixed lists** (varchar + CHECK); labels live in the Flutter `.arb` files; the API carries codes only. |
| E5 | Coaches create, edit and soft-delete only their own exercises (single language, no translation). Global exercises are read-only; **Duplicate** copies a global or own exercise into the coach's own exercises. Clients do not browse the library. |
| E6 | Media: `video_url` stays as a nullable, unused column. No upload, no storage, no player in this slice. The detail page reserves a media area with a placeholder. A later media slice adds coach upload (MP4/GIF to MinIO) and an inline looping `video_player`; the reference look is `docs/design/exercices-example/` (third-party content, reference only, never shipped). |
| E7 | UI location: the sidebar's **Workouts** item with an **Exercises** tab (`/coach/workouts/exercises`). 3b adds a **Plans** tab and makes it the default. No mockup: the screens follow `docs/design/coach-dashboard/coach-client-list.html` and the exercise page screenshot in `docs/design/exercices-example/`. |
| E8 | Extra exercise details (tracking type for timed/distance work, tempo, difficulty, tags) are out of scope; added later as a scope change if needed. |

## 3. Data model

### 3.1 `exercise` – migration `V4__exercise.sql`

| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| name | varchar(120) not null | |
| primary_muscle_group | varchar(30) not null | CHECK in the muscle group list |
| secondary_muscle_groups | varchar(30)[] not null default '{}' | CHECK `secondary_muscle_groups <@ ARRAY[...]` and `NOT (primary_muscle_group = ANY(secondary_muscle_groups))` |
| equipment | varchar(30) null | CHECK in the equipment list |
| instructions | text not null default '' | plain text, line breaks kept |
| video_url | varchar(500) null | unused until the media slice |
| owner_id | uuid null FK → app_user `ON DELETE CASCADE` | null = global |
| created_at, updated_at | timestamptz not null | |
| deleted_at | timestamptz null | soft delete; only own exercises are ever deleted |

**Muscle groups (15):** `CHEST`, `BACK`, `SHOULDERS`, `BICEPS`, `TRICEPS`, `FOREARMS`, `ABS`, `OBLIQUES`, `GLUTES`, `QUADRICEPS`, `HAMSTRINGS`, `CALVES`, `ADDUCTORS`, `ABDUCTORS`, `FULL_BODY`.

**Equipment (10):** `BARBELL`, `DUMBBELL`, `KETTLEBELL`, `MACHINE`, `CABLE`, `BODYWEIGHT`, `BAND`, `SMITH_MACHINE`, `EZ_BAR`, `OTHER`.

**Indexes:** `(owner_id) WHERE deleted_at IS NULL`; `(lower(name))`.

No name uniqueness: a coach may have "Squat" and "Squat (copy)".

`ON DELETE CASCADE` on `owner_id` is safe today (no workouts reference exercises yet). Coach account deletion is still open (§10 #2); when it is decided, and once 3b makes workouts reference exercises, this may change to blocking deletion.

Adding a value to either list later = a migration that replaces the CHECK + a new `.arb` key + the Java enum value.

### 3.2 Seed – migration `V5__seed_global_exercises.sql`

Plain SQL `INSERT`s with fixed UUIDs, `owner_id = null`, English names, 2–4 lines of instructions each (written during implementation, reviewed in the migration diff). Once applied, corrections go in new migrations.

### 3.3 Domain model changes (`docs/domain-model.md`, updated as the first implementation step)

- §7 `exercise`: column types and lengths above; fixed lists for muscle groups and equipment; `secondary_muscle_groups` as `varchar(30)[]`; `instructions` not null default ''.
- §8.1: `exercise_translation` marked **deferred** (global exercises English only until translations are added).
- §9: new decision #33 summarizing E2–E6.
- §10 #5: answered (English seed, written for the project; Romanian later).
- §11 step 3: split into 3a / 3b / 3c.

`CLAUDE.md` stays unchanged (its translation-table rule applies when translations arrive).

## 4. Global exercise list (100) – for review

Format: name — primary — secondary — equipment.

**Chest**
1. Barbell Bench Press — CHEST — TRICEPS, SHOULDERS — BARBELL
2. Incline Barbell Bench Press — CHEST — SHOULDERS, TRICEPS — BARBELL
3. Dumbbell Bench Press — CHEST — TRICEPS, SHOULDERS — DUMBBELL
4. Incline Dumbbell Press — CHEST — SHOULDERS, TRICEPS — DUMBBELL
5. Dumbbell Fly — CHEST — SHOULDERS — DUMBBELL
6. Cable Crossover — CHEST — SHOULDERS — CABLE
7. Machine Chest Press — CHEST — TRICEPS, SHOULDERS — MACHINE
8. Pec Deck Fly — CHEST — SHOULDERS — MACHINE
9. Push-Up — CHEST — TRICEPS, SHOULDERS, ABS — BODYWEIGHT
10. Chest Dip — CHEST — TRICEPS, SHOULDERS — BODYWEIGHT
11. Smith Machine Incline Press — CHEST — SHOULDERS, TRICEPS — SMITH_MACHINE

**Back**
12. Conventional Deadlift — BACK — GLUTES, HAMSTRINGS, FOREARMS — BARBELL
13. Barbell Bent-Over Row — BACK — BICEPS, FOREARMS — BARBELL
14. Pull-Up — BACK — BICEPS, FOREARMS — BODYWEIGHT
15. Chin-Up — BACK — BICEPS — BODYWEIGHT
16. Lat Pulldown — BACK — BICEPS — CABLE
17. Seated Cable Row — BACK — BICEPS — CABLE
18. One-Arm Dumbbell Row — BACK — BICEPS — DUMBBELL
19. T-Bar Row — BACK — BICEPS — BARBELL
20. Chest-Supported Machine Row — BACK — BICEPS — MACHINE
21. Straight-Arm Cable Pulldown — BACK — — CABLE
22. Assisted Pull-Up — BACK — BICEPS — MACHINE
23. Inverted Row — BACK — BICEPS — BODYWEIGHT
24. Back Extension — BACK — GLUTES, HAMSTRINGS — OTHER
25. Barbell Shrug — BACK — FOREARMS — BARBELL
26. Dumbbell Shrug — BACK — FOREARMS — DUMBBELL

**Shoulders**
27. Band Pull-Apart — SHOULDERS — BACK — BAND
28. Overhead Barbell Press — SHOULDERS — TRICEPS — BARBELL
29. Seated Dumbbell Shoulder Press — SHOULDERS — TRICEPS — DUMBBELL
30. Arnold Press — SHOULDERS — TRICEPS — DUMBBELL
31. Dumbbell Lateral Raise — SHOULDERS — — DUMBBELL
32. Cable Lateral Raise — SHOULDERS — — CABLE
33. Dumbbell Front Raise — SHOULDERS — CHEST — DUMBBELL
34. Reverse Dumbbell Fly — SHOULDERS — BACK — DUMBBELL
35. Face Pull — SHOULDERS — BACK — CABLE
36. Machine Shoulder Press — SHOULDERS — TRICEPS — MACHINE
37. Upright Row — SHOULDERS — BACK, BICEPS — EZ_BAR
38. Reverse Pec Deck — SHOULDERS — BACK — MACHINE

**Biceps**
39. Barbell Curl — BICEPS — FOREARMS — BARBELL
40. EZ-Bar Curl — BICEPS — FOREARMS — EZ_BAR
41. Dumbbell Curl — BICEPS — FOREARMS — DUMBBELL
42. Hammer Curl — BICEPS — FOREARMS — DUMBBELL
43. Incline Dumbbell Curl — BICEPS — — DUMBBELL
44. Preacher Curl — BICEPS — — EZ_BAR
45. Cable Curl — BICEPS — FOREARMS — CABLE
46. Concentration Curl — BICEPS — — DUMBBELL

**Triceps**
47. Close-Grip Bench Press — TRICEPS — CHEST, SHOULDERS — BARBELL
48. Triceps Pushdown — TRICEPS — — CABLE
49. Overhead Cable Triceps Extension — TRICEPS — — CABLE
50. EZ-Bar Skull Crusher — TRICEPS — — EZ_BAR
51. Overhead Dumbbell Triceps Extension — TRICEPS — — DUMBBELL
52. Dumbbell Kickback — TRICEPS — — DUMBBELL
53. Bench Dip — TRICEPS — CHEST, SHOULDERS — BODYWEIGHT
54. Diamond Push-Up — TRICEPS — CHEST — BODYWEIGHT

**Forearms**
55. Barbell Wrist Curl — FOREARMS — — BARBELL
56. Reverse Barbell Curl — FOREARMS — BICEPS — BARBELL
57. Farmer's Carry — FOREARMS — BACK, ABS — DUMBBELL

**Abs and obliques**
58. Plank — ABS — OBLIQUES, SHOULDERS — BODYWEIGHT
59. Crunch — ABS — — BODYWEIGHT
60. Hanging Leg Raise — ABS — OBLIQUES, FOREARMS — BODYWEIGHT
61. Cable Crunch — ABS — — CABLE
62. Ab Wheel Rollout — ABS — SHOULDERS, BACK — OTHER
63. Dead Bug — ABS — — BODYWEIGHT
64. Side Plank — OBLIQUES — ABS — BODYWEIGHT
65. Russian Twist — OBLIQUES — ABS — BODYWEIGHT
66. Pallof Press — OBLIQUES — ABS — CABLE
67. Cable Woodchopper — OBLIQUES — ABS, SHOULDERS — CABLE

**Glutes**
68. Barbell Hip Thrust — GLUTES — HAMSTRINGS — BARBELL
69. Glute Bridge — GLUTES — HAMSTRINGS — BODYWEIGHT
70. Cable Glute Kickback — GLUTES — HAMSTRINGS — CABLE
71. Kettlebell Swing — GLUTES — HAMSTRINGS, BACK, SHOULDERS — KETTLEBELL

**Quadriceps**
72. Barbell Back Squat — QUADRICEPS — GLUTES, HAMSTRINGS, ADDUCTORS — BARBELL
73. Barbell Front Squat — QUADRICEPS — GLUTES, ABS — BARBELL
74. Goblet Squat — QUADRICEPS — GLUTES — DUMBBELL
75. Leg Press — QUADRICEPS — GLUTES, HAMSTRINGS — MACHINE
76. Hack Squat — QUADRICEPS — GLUTES — MACHINE
77. Leg Extension — QUADRICEPS — — MACHINE
78. Bulgarian Split Squat — QUADRICEPS — GLUTES, HAMSTRINGS — DUMBBELL
79. Dumbbell Walking Lunge — QUADRICEPS — GLUTES, HAMSTRINGS — DUMBBELL
80. Dumbbell Step-Up — QUADRICEPS — GLUTES — DUMBBELL
81. Smith Machine Squat — QUADRICEPS — GLUTES — SMITH_MACHINE
82. Bodyweight Squat — QUADRICEPS — GLUTES — BODYWEIGHT

**Hamstrings**
83. Romanian Deadlift — HAMSTRINGS — GLUTES, BACK — BARBELL
84. Dumbbell Romanian Deadlift — HAMSTRINGS — GLUTES, BACK — DUMBBELL
85. Lying Leg Curl — HAMSTRINGS — CALVES — MACHINE
86. Seated Leg Curl — HAMSTRINGS — — MACHINE
87. Good Morning — HAMSTRINGS — GLUTES, BACK — BARBELL
88. Nordic Hamstring Curl — HAMSTRINGS — — BODYWEIGHT

**Calves**
89. Standing Calf Raise — CALVES — — MACHINE
90. Seated Calf Raise — CALVES — — MACHINE

**Adductors and abductors**
91. Hip Adduction Machine — ADDUCTORS — — MACHINE
92. Copenhagen Plank — ADDUCTORS — OBLIQUES — BODYWEIGHT
93. Hip Abduction Machine — ABDUCTORS — GLUTES — MACHINE
94. Banded Lateral Walk — ABDUCTORS — GLUTES — BAND

**Full body**
95. Barbell Thruster — FULL_BODY — QUADRICEPS, SHOULDERS, GLUTES — BARBELL
96. Burpee — FULL_BODY — CHEST, QUADRICEPS, ABS — BODYWEIGHT
97. Kettlebell Clean and Press — FULL_BODY — SHOULDERS, GLUTES, HAMSTRINGS — KETTLEBELL
98. Power Clean — FULL_BODY — HAMSTRINGS, GLUTES, BACK, QUADRICEPS — BARBELL
99. Sled Push — FULL_BODY — QUADRICEPS, GLUTES, CALVES — OTHER
100. Mountain Climber — FULL_BODY — ABS, SHOULDERS, QUADRICEPS — BODYWEIGHT

Every muscle group is a primary at least once; every equipment value is used at least once. Timed exercises (plank, carries, sled push) are in the list; how they are planned (seconds vs reps) is a 3b question (see E8).

## 5. API

Contract first in `docs/api/openapi.yaml`, then the Flutter client is regenerated. Base `/api/v1`, `bearerAuth`, COACH only through the existing `/coach/**` rule. Pagination and errors as `/coach/clients` (`page` zero-based, `size` default 20 max 100; RFC 9457 `ProblemDetail` with `code` and `errors[]`).

| Endpoint | Response | Purpose |
|---|---|---|
| `GET /coach/exercises` | `200 ExerciseListPage` | global + own non-deleted exercises, ordered by name |
| `GET /coach/exercises/{id}` | `200 Exercise` | a global exercise or one of mine, including my soft-deleted ones (3b workouts still show them) |
| `POST /coach/exercises` | `201 Exercise` | create my exercise |
| `PUT /coach/exercises/{id}` | `200 Exercise` | full update of my exercise |
| `DELETE /coach/exercises/{id}` | `204` | soft delete of my exercise |
| `POST /coach/exercises/{id}/duplicate` | `201 Exercise` | copy a global or own exercise into my exercises |

**List parameters:** `q` (case-insensitive substring of the name, max 100), `muscle` (`MuscleGroup`; matches primary **or** secondary), `equipment` (`Equipment`), `scope` (`ALL` default, `GLOBAL`, `MINE`), `page`, `size`.

**Schemas:**
- `MuscleGroup`, `Equipment`: string enums with the lists in §3.1.
- `ExerciseScope`: `GLOBAL`, `MINE`.
- `Exercise`: `id`, `name`, `primaryMuscleGroup`, `secondaryMuscleGroups[]`, `equipment` (nullable), `instructions`, `videoUrl` (nullable, always null for now), `scope`, `deleted`.
- `ExerciseListItem`: `id`, `name`, `primaryMuscleGroup`, `secondaryMuscleGroups[]`, `equipment` (nullable), `scope`.
- `ExerciseListPage`: `items[]`, `page`, `size`, `totalItems`, `totalPages` (same shape as `ClientListPage`).
- `ExerciseRequest`: `name` (trimmed, 1–120), `primaryMuscleGroup`, `secondaryMuscleGroups` (optional, default empty; no duplicates; must not contain the primary), `equipment` (nullable), `instructions` (optional, max 5000). No `videoUrl` until the media slice.

**Duplicate:** copies `name`, muscle groups, `equipment`, `instructions`, `video_url`; new `id`, `owner_id` = me, fresh timestamps, not deleted. Name = `<name> (copy)`; if that exceeds 120 characters, the original name is cut so the result is exactly 120 characters ending in ` (copy)`.

**Errors:**

| Case | Status | `code` |
|---|---|---|
| unknown id, or another coach's exercise | 404 | `EXERCISE_NOT_FOUND` |
| `PUT` / `DELETE` / `duplicate` on my soft-deleted exercise | 404 | `EXERCISE_NOT_FOUND` |
| `PUT` / `DELETE` on a global exercise | 403 | `EXERCISE_READ_ONLY` |
| secondary contains the primary | 400 | `VALIDATION_FAILED`, field error `SECONDARY_INCLUDES_PRIMARY` on `secondaryMuscleGroups` |
| other invalid input (blank/long name, unknown enum, duplicates in secondary, long instructions) | 400 | `VALIDATION_FAILED` with field errors, following the existing validation codes |
| CLIENT or ADMIN | 403 | existing access-denied response |

A `PENDING` (unverified) coach may use the library.

## 6. Backend

New feature package `com.anafitlab.backend.workout` (3b and 3c add to it):

```
workout/
  controller/ ExerciseController         HTTP ⇄ DTOs only
  service/    ExerciseService            get / create / update / delete / duplicate; ownership rules
              ExerciseListService        filters → page of list items
  repository/ ExerciseRepository         Spring Data JPA
              ExerciseListQuery          NamedParameterJdbcTemplate, same style as ClientListQuery
  entity/     Exercise, MuscleGroup, Equipment
  dto/        ExerciseRequest, ExerciseResponse, ExerciseListItem, ExerciseListPage, ExerciseScope
  util/       DuplicateNames             "(copy)" naming and trimming
```

- **Read access** (`get`, `duplicate` source): global, or `owner_id` = current coach; otherwise `EXERCISE_NOT_FOUND`. `duplicate` additionally rejects my deleted exercise.
- **Write access** (`update`, `delete`): read access, then global → `EXERCISE_READ_ONLY`, deleted → `EXERCISE_NOT_FOUND`.
- Current coach from the existing `CurrentUser`, never from request parameters.
- **Validation:** Bean Validation on `ExerciseRequest`; a small class-level constraint for "no duplicates in secondary, secondary does not contain primary". The DB CHECK is the backstop.
- **List query:** `deleted_at IS NULL AND (owner_id IS NULL OR owner_id = :me)`, narrowed by `scope`; `lower(name) LIKE :pattern ESCAPE '\\'` with `%`/`_`/`\\` escaped; the private `escapeLike` in `ClientListQuery` moves to a shared helper in `common/` (e.g. `common/util/LikePatterns`) used by both queries; `muscle` → `(primary_muscle_group = :m OR :m = ANY(secondary_muscle_groups))`; `equipment = :e`; `ORDER BY lower(name), id`; a separate count query.
- **Entity mapping:** enums as `@Enumerated(STRING)`; `secondary_muscle_groups` as a `varchar(30)[]` column mapped to a list of `MuscleGroup` (Hibernate array mapping, verified against `ddl-auto=validate`).
- **Errors:** new codes added to the existing error catalog, `detail` messages in `MessageSource` (ro/en).

## 7. Frontend

**Navigation and routes:**
- Sidebar **Workouts** becomes active → `/coach/workouts`, which redirects to `/coach/workouts/exercises` (3b changes the default to Plans).
- A `WorkoutsTabs` header with one tab, **Exercises**, for now.
- `/coach/workouts/exercises` – list; filters in the URL: `?q=&muscle=&equipment=&scope=&page=` (page one-based in the URL, as in the client list).
- `/coach/workouts/exercises/new` – create.
- `/coach/workouts/exercises/:id` – detail.
- `/coach/workouts/exercises/:id/edit` – edit.

**Files** in `app/lib/features/coach/workouts/` (one responsibility per file, following `features/coach/clients/`):

| File | Responsibility |
|---|---|
| `workouts_tabs.dart` | tab header for the Workouts area |
| `exercises/exercise_list_query.dart` | search, filters and page; URL round-trip; a new search/filter resets to page 1 |
| `exercises/exercises_repository.dart` | wraps the generated client, throws `ApiError`; `exerciseListProvider` (family by query, no retry), `exerciseProvider` (family by id) |
| `exercises/exercises_page.dart` | debounced search, muscle and equipment dropdowns, `All / Global / Mine` segmented control, rows (name, primary muscle, equipment, "Mine" badge), pagination, loading / empty / error-with-Retry states, "New exercise" button |
| `exercises/exercise_detail_page.dart` | title; chips (primary, secondary, equipment); 16:9 media placeholder panel with a fitness icon; instructions; actions Duplicate (always), Edit and Delete (mine only, Delete via the existing confirm dialog) |
| `exercises/exercise_form_page.dart` | create and edit: name, primary (dropdown), secondary (filter chips, the selected primary hidden), equipment (dropdown with "None"), instructions (multi-line); server field errors shown on the fields |
| `exercises/exercise_labels.dart` | muscle group and equipment code → localized label |

**Behaviour:** after create, edit or duplicate → open that exercise's detail page and invalidate the list; after delete → back to the list with a snackbar. Phone width: filters wrap, rows stack. All strings in `app_en.arb` and `app_ro.arb` (including the 15 muscle groups and 10 equipment labels); `app_localizations*.dart` regenerated, never hand-edited.

**Not in 3a:** media upload/player, the plan exercise picker (3b), anything for clients.

## 8. Testing

**Backend integration** (`workout/ExerciseLibraryTest`, Testcontainers, existing test base):
- List: global + mine; never another coach's or deleted; each filter (`q` case-insensitive with escaped `%`/`_`, `muscle` on primary and on secondary, `equipment`, `scope`); ordering; pagination.
- Detail: global, mine, my deleted (`deleted: true`); another coach's and unknown → 404.
- Create and update: happy path; validation (blank name, 121-character name, unknown enum, secondary includes primary, duplicates in secondary, 5001-character instructions).
- Write protection: `PUT`/`DELETE` global → 403 `EXERCISE_READ_ONLY`; another coach's → 404; my deleted → 404.
- Delete: gone from the list, detail returns `deleted: true`.
- Duplicate: of global and of mine; `(copy)` suffix; long name trimmed to 120; duplicating my deleted exercise → 404.
- Roles: CLIENT and ADMIN → 403; PENDING coach allowed.
- Seed: 100 global exercises present.

**Backend unit:** the secondary-muscle constraint; `DuplicateNames` trimming.

**Flutter** (`flutter_test`): `ExerciseListQuery` URL round-trip; form validation and the request it sends; detail page shows Edit/Delete only for mine; list page empty and error states.

**Manual browser check** (as in earlier slices): search and filter the seed; create, edit, duplicate, delete; switch to RO (labels translated, names English); phone width.

## 9. Delivery order

Each step is a separate commit on `feature/exercise-library`:

1. `docs/domain-model.md` updates (§3.3).
2. `docs/api/openapi.yaml` endpoints and schemas.
3. `V4__exercise.sql` and `V5__seed_global_exercises.sql`.
4. Backend package and tests.
5. Regenerated Flutter API client.
6. Flutter screens, localization and tests.
7. Manual check notes; merge after the user approves.

## 10. Out of scope

- Exercise media (upload, storage, player) – later media slice (E6).
- `exercise_translation` and Romanian exercise content (E3).
- Tracking type, tempo, difficulty, tags (E8).
- ADMIN management of global exercises (admin slice).
- Diacritic-insensitive search (`unaccent`, §10 #11).
