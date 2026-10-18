# Slice 2a – Client Profile, Health Notes and Goals: Design

**Date:** 2026-10-17
**Status:** design approved section by section; written spec awaiting review
**Scope:** sub-slice 2a of slice 2 (`docs/domain-model.md` §11): `client_profile`, `medical_info` (shown as "health notes"), `goal`. Backend + Flutter.
**Branch:** `feature/client-profile` (worktree `../fitness-platform-client-profile`, from `master` at e9f9f7f)

---

## 1. Goal and success criteria

Slice 2 is split into three sub-slices, each with its own spec, plan and implementation:

| Sub-slice | Content |
|---|---|
| **2a Client profile** (this spec) | profile (birth date, sex, height, activity, BMR formula, diet), health notes, goals |
| 2b Progress tracking | `progress_measurement`, `progress_photo` (MinIO, signed URLs, async deletion) |
| 2c Audit log | `audit_log`, the events from 2a/2b (e.g. `ACCESS_MEDICAL_INFO`), anonymization (§8.2) |

Done when:
1. A client completes and edits their own profile from **My profile** (`/profile`); the home page prompts them until the profile exists.
2. A coach opens a client from the client list (`/coach/clients/{clientId}`) and sees the profile, health notes and goals; with an ACTIVE relationship they can complete/edit the profile (including the BMR formula) and add notes and goals; with a PAUSED one everything is read-only.
3. Notes and goals record their author; only the author edits an entry; either side can close a goal or deactivate/reactivate a note.
4. A new coach sees entries written by a previous coach (read-only for both sides except status changes).
5. ADMIN, other clients and unrelated coaches get `404 CLIENT_NOT_FOUND`.
6. All UI strings exist in Romanian and English.
7. Backend tests (`./mvnw test`) and Flutter tests (`flutter test`) pass; the user checks the running app and approves it.

## 2. Decisions

| # | Decision |
|---|---|
| P1 | Split slice 2 into 2a / 2b / 2c, in that order. |
| P2 | The client completes the profile after signup; signup does not change. An ACTIVE coach can also complete or edit it. The `client_profile` row is created on the first save (no half-empty row). |
| P3 | `bmr_formula` is changed **only by the coach**; the client's form does not show it. Default `MIFFLIN_ST_JEOR`. The body-fat check for Katch-McArdle / Cunningham happens at calculation time (slice 7), not when saving the profile. |
| P4 | Health notes and goals: the client and an ACTIVE coach can add them. **Only the author edits** an entry. **Either side** can close a goal (`ACHIEVED` / `ABANDONED`, final) or set a note's `active` flag (both directions). No DELETE endpoint. |
| P5 | Screens: one shared client-profile page used by the coach (`/coach/clients/{clientId}`) and the client (`/profile`); home page card "Complete your profile". |
| P6 | Coach change (closes `domain-model.md` §10 #1 for this data): the new coach sees all history, including entries from the previous coach, which nobody can edit any more but either side can still close. Messages stay private (slice 4). |
| P7 | API: the same endpoints for both roles under `/clients/{clientId}/…`, guarded by `ClientAccessPolicy`. |
| P8 | `audit_log` writes (`ACCESS_MEDICAL_INFO`) come in 2c; the coach's client list gets no "profile incomplete" marker in this slice. |

## 3. Data model – migration `V6__client_profile.sql`

(The exercise library branch holds V4 and V5. If 2a merges before it, renumber.)

### 3.1 `client_profile`

| Column | Type | Notes |
|---|---|---|
| user_id | uuid PK FK → app_user `ON DELETE CASCADE` | role CLIENT (checked in the service) |
| birth_date | date not null | age 14–100 on the save date (service validation) |
| sex | varchar(10) not null | CHECK `MALE`, `FEMALE` |
| height_cm | numeric(4,1) not null | CHECK 100.0–250.0 |
| activity_level | varchar(20) not null | CHECK `SEDENTARY`, `LIGHT`, `MODERATE`, `ACTIVE`, `VERY_ACTIVE` |
| bmr_formula | varchar(30) not null default `'MIFFLIN_ST_JEOR'` | CHECK the 7 formulas |
| dietary_preference | varchar(20) null | CHECK `VEGETARIAN`, `VEGAN`, `PESCATARIAN` |
| created_at, updated_at | timestamptz not null default now() | |

### 3.2 `medical_info` (health notes)

| Column | Type | Notes |
|---|---|---|
| id | uuid PK default gen_random_uuid() | |
| client_id | uuid not null FK → **app_user** `ON DELETE CASCADE` | not `client_profile`: notes can exist before the profile |
| type | varchar(20) not null | CHECK `INJURY`, `LIMITATION`, `OTHER` |
| description | varchar(500) not null | 1–500 characters, trimmed |
| since_date | date null | not in the future (service validation) |
| active | boolean not null default true | |
| created_by | uuid null FK → app_user `ON DELETE SET NULL` | **new**; null = author account deleted |
| created_at, updated_at | timestamptz not null default now() | |

Index `ix_medical_info_client (client_id)`.

### 3.3 `goal`

| Column | Type | Notes |
|---|---|---|
| id | uuid PK default gen_random_uuid() | |
| client_id | uuid not null FK → **app_user** `ON DELETE CASCADE` | |
| type | varchar(20) not null | CHECK `WEIGHT_LOSS`, `MUSCLE_GAIN`, `MAINTENANCE`, `PERFORMANCE`, `CUSTOM` |
| description | varchar(200) null | **new**; required when `type = CUSTOM`: CHECK `type <> 'CUSTOM' OR description IS NOT NULL` |
| start_value, target_value | numeric(7,2) null | |
| unit | varchar(10) null | CHECK `KG`, `CM`, `PERCENT` |
| target_date | date null | |
| status | varchar(20) not null default `'ACTIVE'` | CHECK `ACTIVE`, `ACHIEVED`, `ABANDONED` |
| set_by | uuid null FK → app_user `ON DELETE SET NULL` | null = author account deleted |
| created_at, updated_at | timestamptz not null default now() | |
| closed_at | timestamptz null | **new**; set when status leaves ACTIVE; CHECK `(status = 'ACTIVE') = (closed_at IS NULL)` |

CHECK: `start_value`, `target_value`, `unit` are all null or all set. Index `ix_goal_client (client_id)`.

### 3.4 Domain model changes (applied to `docs/domain-model.md` with this spec, decision #34)

1. `medical_info.created_by` (new) and `goal.set_by` are nullable, `ON DELETE SET NULL`.
2. `medical_info.client_id` and `goal.client_id` reference `app_user`, not `client_profile`.
3. `goal.description` (new), required for `CUSTOM`; `goal.closed_at` (new); timestamps on all three tables.
4. Value lists for `sex`, `dietary_preference`, `goal.unit`.
5. §10 #1 (coach change) answered for slice 2a data: the new coach sees the history.

Account deletion (§8.2) for these tables is covered by `ON DELETE CASCADE` from `app_user`.

## 4. API (`docs/api/openapi.yaml`, tag `client-profile`)

Every endpoint first calls `ClientAccessPolicy`: `requireReadAccess` for GET (the client, or a coach with an ACTIVE/PAUSED relationship), `requireWriteAccess` for everything else (the client, or a coach with an ACTIVE relationship). Failure → `404 CLIENT_NOT_FOUND`. The path id must belong to a CLIENT user; any other id also gives `404 CLIENT_NOT_FOUND`.

### 4.1 Client summary

`GET /clients/{clientId}` → `200 {id, firstName, lastName, email, relationshipStatus, canWrite}`. `relationshipStatus` is `ACTIVE`/`PAUSED` for a coach, null for the client. `canWrite` follows `requireWriteAccess`.

### 4.2 Profile

- `GET /clients/{clientId}/profile` → `200 ClientProfile` or `404 CLIENT_PROFILE_NOT_FOUND`.
- `PUT /clients/{clientId}/profile` → full replacement; `201` on first save, `200` after. Body: `birthDate`, `sex`, `heightCm`, `activityLevel`, `dietaryPreference` (nullable), `bmrFormula` (optional).
  - Coach: any `bmrFormula`; omitted = keep current (or default on create).
  - Client: omitted or equal to the current value; otherwise `403 BMR_FORMULA_COACH_ONLY`. On a client's first save it is `MIFFLIN_ST_JEOR`.
- `ClientProfile` = the fields above + `updatedAt`.

### 4.3 Health notes and goals

| Endpoint | Result |
|---|---|
| `GET /clients/{clientId}/health-notes` | `200 [HealthNote]`: active first, then inactive; each group newest `updatedAt` first |
| `POST /clients/{clientId}/health-notes` | `201 HealthNote`; body `type`, `description`, `sinceDate?`; author = caller |
| `PUT /clients/{clientId}/health-notes/{id}` | `200 HealthNote`; author only; full replacement of `type`, `description`, `sinceDate` (same body as POST) |
| `PATCH /clients/{clientId}/health-notes/{id}` | `200 HealthNote`; either side with write access; body `{active}` (required) |
| `GET /clients/{clientId}/goals` | `200 [Goal]`: ACTIVE first (newest `createdAt` first), then closed (newest `closedAt` first) |
| `POST /clients/{clientId}/goals` | `201 Goal`; body `type`, `description?`, `startValue?`, `targetValue?`, `unit?`, `targetDate?`; author = caller |
| `PUT /clients/{clientId}/goals/{id}` | `200 Goal`; author only; full replacement of the create fields |
| `PATCH /clients/{clientId}/goals/{id}` | `200 Goal`; either side with write access; body `{status}` (required, `ACHIEVED` or `ABANDONED`) |

PUT and PATCH rules (amendment A1: PATCH cannot clear optional fields, so editing and status changes are separate calls). Checked in this order:
1. Single-field bean validation (`@Valid`) → `400`. This runs first, by project convention.
2. Access (`ClientAccessPolicy`) → `404 CLIENT_NOT_FOUND`.
3. Unknown id or another client's entry → `404 HEALTH_NOTE_NOT_FOUND` / `GOAL_NOT_FOUND`.
4. Goal already closed → `409 GOAL_CLOSED` (PUT and PATCH).
5. PUT only: caller is not the author (including author null) → `403 NOT_AUTHOR`.
6. Cross-field / service validation → `400` (e.g. `IN_FUTURE`, `TOO_LONG` on the trimmed description, `UNIT_INCOMPLETE`; the merged goal is validated like a create). PATCH goal with `status: ACTIVE` → `400` field `status`, code `INVALID_STATUS_TRANSITION`. Closing sets `closed_at`.

Response items: all fields + `createdBy` / `setBy` as `{id, firstName, lastName, role}` or null, `canEdit` (caller is the author and has write access; for a goal, also not closed), `canChangeStatus` (caller has write access; for a goal, also not closed).

### 4.4 Validation

`400` ProblemDetails with `errors[]` codes as today (`REQUIRED`, `TOO_LONG`, …) plus `OUT_OF_RANGE` (height, age), `IN_FUTURE` (`sinceDate`), `UNIT_INCOMPLETE` (values/unit not all set or all null), `DESCRIPTION_REQUIRED` (CUSTOM goal), `INVALID_STATUS_TRANSITION`. Messages ro/en through `MessageSource`. "Today" for the age bounds and `IN_FUTURE` is the date in the client's own timezone (`app_user.timezone`), not UTC; heights and goal values are validated after rounding to their stored scale.

## 5. Backend structure

New feature package `profile` (`com.anafitlab.backend.profile`), layered like the others:
- `entity/`: `ClientProfile`, `HealthNote` (table `medical_info`), `Goal`, enums `Sex`, `ActivityLevel`, `BmrFormula`, `DietaryPreference`, `HealthNoteType`, `GoalType`, `GoalUnit`, `GoalStatus`.
- `repository/`: Spring Data repositories.
- `service/`: `ClientSummaryService`, `ClientProfileService`, `HealthNoteService`, `GoalService`. Each calls `ClientAccessPolicy` first, then applies the author / coach-only / closed rules. A small `AuthorView` record and author lookup shared by notes and goals.
- `controller/`, `dto/`: one controller per resource; DTO records with bean validation for single-field rules, cross-field rules in the services.

## 6. Flutter

New feature folder `app/lib/features/client_profile/`:
- `client_profile_repository.dart`: wraps the generated client.
- `client_profile_page.dart`: takes `clientId`; header from `GET /clients/{id}` (name, "Paused – read only" badge); three sections that load in parallel and each show their own loading / error + retry state.
- `profile_section.dart`: "Profile not completed yet" + **Complete profile** (if `canWrite`), or the values + **Edit**. Form in a dialog; the BMR formula field only for a coach.
- `health_notes_section.dart`, `goals_section.dart`: lists with author ("added by Ana · coach"), inactive/closed entries muted; **Add** (if `canWrite`), **Edit** (if `canEdit`), **Mark inactive / active**, **Mark achieved / abandoned** (if `canChangeStatus`; closing asks for confirmation). Forms in dialogs.

Routes: `/coach/clients/:clientId` inside `CoachShell` (ACTIVE and PAUSED rows in the client list become clickable; INVITED and ENDED are not); `/profile` for a client. `HomePage` (client) shows a **Complete your profile** card on `404 CLIENT_PROFILE_NOT_FOUND`, otherwise a **My profile** link.

Labels and enum values in `app_ro.arb` / `app_en.arb`; new error codes in `error_messages.dart`. API client regenerated from `openapi.yaml`.

## 7. Testing

Backend (Testcontainers), one class per resource:
- Access matrix for every endpoint: the client, another client, ACTIVE coach, PAUSED coach (reads ok, writes 404), ENDED coach, unrelated coach, ADMIN, non-client id.
- Field validation incl. `UNIT_INCOMPLETE`, `DESCRIPTION_REQUIRED`, age and height bounds, `sinceDate` in the future.
- Rules: `BMR_FORMULA_COACH_ONLY` (and a client resending the current value passes), `NOT_AUTHOR`, `GOAL_CLOSED`, `INVALID_STATUS_TRANSITION`, `canEdit` / `canChangeStatus` per caller, a new coach seeing the previous coach's entries with `canEdit = false`, `201` vs `200` on PUT.
- Deleting a client removes profile, notes and goals; deleting an author sets `createdBy` / `setBy` to null.

Flutter (widget tests): page states (not completed, loaded, one section failing while the others render), buttons following the server flags, PAUSED read-only, form validation, the BMR field only for the coach, home card, clickable client-list rows.

Final step: browser check by the user (coach and client, RO and EN, phone width).
