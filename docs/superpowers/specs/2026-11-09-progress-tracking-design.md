# Slice 2b – Progress Tracking (measurements): Design

**Date:** 2026-11-09
**Status:** design approved section by section; written spec awaiting review
**Scope:** sub-slice **2b** of slice 2 (`docs/domain-model.md` §11), after 2a (client profile) and 3c (client workouts). Body measurements recorded by the client or the coach, a history list and a line chart. **No progress photos** (dropped by the user on 2026-11-09; `progress_photo` and MinIO are not built). Backend + Flutter.
**Branch:** `feature/progress-tracking` (from master 62b5204)

---

## 1. Goal and success criteria

Coaches and clients want to see whether the body changes over time. Today the app has no place for weight or circumferences.

Success:
- The client logs a weigh-in (or any of the measurements) in a few taps from the Progress menu item, including for an earlier day.
- The coach adds a measurement during an in-person check and the client sees who recorded it.
- Both see the same Progress page: a line chart per metric over 3 months / 6 months / 1 year / all, the change over that range, and the full history.
- The client's profile page shows a compact summary (latest weight and change).
- Access follows 2a exactly; a new coach sees the full history.

## 2. Decisions

| # | Question | Decision |
|---|---|---|
| 1 | Who records measurements | **Both** the client and the coach (ACTIVE relationship). Each edits / deletes only their own entries (as 2a goals and health notes). |
| 2 | Fields | As the domain model: weight (kg), body fat (%), circumferences waist / hips / chest / arm / thigh (cm), notes. All optional; at least one number required. |
| 3 | How progress is shown | History list + line chart (`fl_chart`, dependency approved by the user) with a metric selector and a range 3M / 6M / 1Y / All, plus the latest value and the change over the range. |
| 4 | Where it lives | A Progress card on the shared profile page **and** a Progress item in the client's navigation; one full Progress page shared by coach and client. |
| 5 | Dating | **Day only** (`measured_on date`), default the client's today, earlier days allowed, no future days, several entries per day allowed. |
| A | Approach | One endpoint set `/clients/{clientId}/measurements` serving both roles (2a pattern); the app builds the chart and the change from the list; circumferences as five numeric columns instead of `jsonb`. |

Defaults taken without a separate question (stated during the design): access exactly as 2a (#31: the client their own data; a coach reads with ACTIVE or PAUSED, writes with ACTIVE; ENDED nothing; a new coach sees the history); ranges weight 20–400 kg, body fat 2–70 %, circumferences 10–300 cm; no notifications (slice 8).

## 3. Data model

### 3.1 Migration `V13__progress_measurement.sql`

```sql
CREATE TABLE progress_measurement (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id    uuid          NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    measured_on  date          NOT NULL,
    weight_kg    numeric(5, 2),
    body_fat_pct numeric(4, 1),
    waist_cm     numeric(4, 1),
    hips_cm      numeric(4, 1),
    chest_cm     numeric(4, 1),
    arm_cm       numeric(4, 1),
    thigh_cm     numeric(4, 1),
    notes        varchar(1000),
    recorded_by  uuid REFERENCES app_user (id) ON DELETE SET NULL,
    created_at   timestamptz   NOT NULL DEFAULT now(),
    updated_at   timestamptz   NOT NULL DEFAULT now(),
    CONSTRAINT ck_measurement_weight CHECK (weight_kg IS NULL OR weight_kg BETWEEN 20 AND 400),
    CONSTRAINT ck_measurement_body_fat CHECK (body_fat_pct IS NULL OR body_fat_pct BETWEEN 2 AND 70),
    CONSTRAINT ck_measurement_waist CHECK (waist_cm IS NULL OR waist_cm BETWEEN 10 AND 300),
    CONSTRAINT ck_measurement_hips CHECK (hips_cm IS NULL OR hips_cm BETWEEN 10 AND 300),
    CONSTRAINT ck_measurement_chest CHECK (chest_cm IS NULL OR chest_cm BETWEEN 10 AND 300),
    CONSTRAINT ck_measurement_arm CHECK (arm_cm IS NULL OR arm_cm BETWEEN 10 AND 300),
    CONSTRAINT ck_measurement_thigh CHECK (thigh_cm IS NULL OR thigh_cm BETWEEN 10 AND 300),
    CONSTRAINT ck_measurement_has_value CHECK (num_nonnulls(weight_kg, body_fat_pct, waist_cm, hips_cm,
        chest_cm, arm_cm, thigh_cm) >= 1)
);

CREATE INDEX ix_measurement_client_day ON progress_measurement (client_id, measured_on DESC, created_at DESC);
```

- Deleting the client's account removes their measurements (cascade, §8.2). Deleting a coach's account keeps the entries they recorded, with `recorded_by` null (shown as a deleted author, like 2a).
- `IntegrationTestBase` adds `progress_measurement` to its truncate list.

### 3.2 Existing code reused

- `ClientAccessPolicy` (`client/service/`): `requireReadAccess`, `requireWriteAccess`, `canWrite`.
- `ClientToday` (`profile/service/`): the client's today in their timezone.
- `AuthorLookup` + `AuthorResponse` / OpenAPI `Author` (`profile/`): who recorded an entry.
- `FieldValidationException` (`common/error/`): field errors with `{field, code}`.

### 3.3 Domain model changes (v0.17, decision #41)

- `progress_measurement`: `measured_at timestamptz` → `measured_on date`; `circumferences jsonb` → `waist_cm`, `hips_cm`, `chest_cm`, `arm_cm`, `thigh_cm`; new `recorded_by`, `updated_at`; ranges and the "at least one value" rule.
- `progress_photo`: marked as not built (photos dropped for now).
- Decision #41 records the decisions of §2.

## 4. API (`docs/api/openapi.yaml`, tag `progress`)

| Operation | Method and path | Body / query | Response |
|---|---|---|---|
| `listMeasurements` | `GET /clients/{clientId}/measurements` | `from` (date, optional; `measured_on >= from`) | 200 `MeasurementList` `{items: Measurement[]}`, newest first |
| `createMeasurement` | `POST /clients/{clientId}/measurements` | `MeasurementRequest` | 201 `Measurement` |
| `updateMeasurement` | `PUT /clients/{clientId}/measurements/{id}` | `MeasurementRequest` | 200 `Measurement` |
| `deleteMeasurement` | `DELETE /clients/{clientId}/measurements/{id}` | – | 204 |

- `MeasurementRequest`: `measuredOn` (date, required), `weightKg`, `bodyFatPct`, `waistCm`, `hipsCm`, `chestCm`, `armCm`, `thighCm` (numbers, nullable), `notes` (string ≤ 1000, nullable; blank → null).
- `Measurement`: `id`, `measuredOn`, the seven values (nullable), `notes`, `recordedBy` (`Author` or null), `createdAt`, `updatedAt`, `canEdit` (bool). All required (nullable where stated).
- Errors:
  - 400 `VALIDATION_FAILED`: a value out of range → that field `OUT_OF_RANGE`; no value → field `values` `REQUIRED`; `measuredOn` after the client's today → `measuredOn` `IN_FUTURE`; `notes` → `TOO_LONG`; `measuredOn` missing → `REQUIRED`.
  - 404 `CLIENT_NOT_FOUND`: no read access, or no write access for a write (this includes a coach whose relationship is PAUSED, exactly as 2a goals and notes).
  - 404 `MEASUREMENT_NOT_FOUND` (new code): the id does not belong to this client.
  - 403 `NOT_AUTHOR`: update / delete of someone else's entry.
- New code `MEASUREMENT_NOT_FOUND` gets `error.MEASUREMENT_NOT_FOUND` in `messages.properties` / `messages_ro.properties`, `error_MEASUREMENT_NOT_FOUND` in `app_en.arb` / `app_ro.arb` and an entry in `core/errors/error_messages.dart`.

## 5. Backend rules

`MeasurementService` in `profile/service/` (next to `GoalService` and `HealthNoteService`), `MeasurementController` in `profile/controller/`, entity `ProgressMeasurement` in `profile/entity/`, `ProgressMeasurementRepository` in `profile/repository/`, DTOs in `profile/dto/`.

- **Read:** `requireReadAccess`. The client reads their own; a coach with ACTIVE or PAUSED reads all the client's measurements, including those recorded by an earlier coach.
- **Create:** `requireWriteAccess`. The client may always add to their own record (no coach needed: it is their own data); a coach needs ACTIVE. `recorded_by` = caller.
- **Update / delete:** `requireWriteAccess`, then the entry must belong to the client (else 404 `MEASUREMENT_NOT_FOUND`), then `recorded_by` must be the caller (else 403 `NOT_AUTHOR`). An entry recorded by a coach who is no longer the current one, or by a deleted account, can no longer be changed by anyone.
- **`canEdit`** = `recorded_by == caller && policy.canWrite(caller, clientId)`.
- **Validation:** bean validation on `MeasurementRequest` (ranges as §3.1, message `OUT_OF_RANGE`), then the service adds `values` `REQUIRED` and `measuredOn` `IN_FUTURE` (`measuredOn.isAfter(clientToday.of(clientId))`). No lower date limit. The compact constructor rounds `weightKg` to 2 decimals and the other values to 1 (`HALF_UP`), strips `notes` and turns blank into null. The database CHECKs back up every rule.
- **Order:** `measured_on DESC, created_at DESC`; `from` filters on `measured_on >= from`.
- **No locking:** each row has one author and no rule depends on other rows.
- Timestamps: `created_at` / `updated_at` via `@CreationTimestamp` / `@UpdateTimestamp`; writes use `saveAndFlush` so responses carry them.

## 6. Frontend (`app/lib/features/progress/`)

### 6.1 Navigation

- Client: `ClientShell` gets a fourth destination, **Progress** (`/progress`), between Workouts and Profile (bottom bar on mobile, side rail on web).
- Coach: `/coach/clients/:clientId/progress`, opened from the Progress card on the client's page, with a back arrow to the client.
- Both routes build `ProgressPage(clientId)`.

### 6.2 Data

- `progress_repository.dart`: `measurementsProvider(clientId, range)` (autoDispose family; `range` ∈ 3M / 6M / 1Y / All → `from` = today minus 3 / 6 / 12 months, or none), create / update / delete that invalidate the client's measurement providers.
- `progress_metrics.dart` (pure, unit-tested): the metric list (weight, body fat, waist, hips, chest, arm, thigh) with unit and value getter; the series for a metric (one point per day; for several entries on the same day the newest `createdAt` wins), sorted by date; latest value; change = latest − first in the series.

### 6.3 Progress card (shared profile page)

On `ClientProfilePage`, after Goals: `ProgressCard(clientId)`. It loads all measurements (no `from`) and shows the latest weight with its date ("72.4 kg · 3 Nov") and the change since the first weight ever ("−4.2 kg since 12 Jan"); without weights it shows the latest entry's date; without entries "No measurements yet". Buttons: **View progress**, **+ Add measurement** (only when the caller can write: the client, or a coach with ACTIVE, from the page's existing `canWrite`).

### 6.4 Progress page

1. Header "Progress" + **Add measurement** (hidden when the caller cannot write).
2. Chart card:
   - Metric chips Weight · Body fat · Waist · Hips · Chest · Arm · Thigh. A metric without data in the range is disabled. Default: Weight, or the first metric with data.
   - Range segmented control 3M · 6M · 1Y · All, default 6M; changing it reloads with `from`.
   - Summary: latest value and the change over the range ("−2.1 kg in 6 months"); neutral colour (losing weight is not always the goal).
   - `fl_chart` `LineChart`, x = date, one point per day; tap shows date and value. Fewer than 2 points → "Add one more measurement to see a chart".
3. History: newest first, grouped by date; each row lists only the filled values ("72.4 kg · 18.5 % · Waist 80 cm"), "by you" / "by <first name>" / "by a deleted account", and the note (two lines, tap to expand). When `canEdit`: ⋮ menu Edit / Delete (delete confirms).
4. Empty state: "No measurements yet" + Add (when allowed).
5. Loading and error states as the other pages (retry).

### 6.5 Add / Edit dialog

Date (date picker, default today, no future days), Weight (kg), Body fat (%), group "Circumferences (cm)" with the five fields, Notes. Decimal comma or dot accepted (same parsing as the workout editor). No number filled → "Enter at least one value" (no request sent). Server field errors appear under their fields; other errors as a snackbar. After saving, the page, the chart and the card refresh.

### 6.6 Formatting and localisation

Numbers in the app's locale ("72,4 kg" in Romanian), dates as elsewhere in the app. Every string in `app_en.arb` and `app_ro.arb`. New dependency: `fl_chart` only (approved).

## 7. Testing

**Backend** (Testcontainers + MockMvc, `profile/MeasurementTest`, plus schema tests):
- Client creates and reads; coach creates, `recordedBy` is the coach; `from` filter; order `measured_on DESC, created_at DESC`; rounding.
- Access: another client / unrelated coach → 404; ENDED coach → 404; PAUSED coach reads, writes → 404 `CLIENT_NOT_FOUND`; a client with no coach can add.
- Authorship: coach cannot edit / delete the client's entry and vice versa (403 `NOT_AUTHOR`); entries of an ended coach have `canEdit = false`; a new coach sees earlier entries.
- Validation: every range boundary; no values → `values` `REQUIRED`; notes only → `values` `REQUIRED`; unknown id → 404 `MEASUREMENT_NOT_FOUND`.
- Future date in the client's timezone: clock `2026-11-16T22:30:00Z`, client `Europe/Bucharest` → 17 Nov accepted, 18 Nov `IN_FUTURE`; a UTC client → 17 Nov `IN_FUTURE`.
- Schema: each CHECK; cascade on client deletion; `recorded_by` set null on author deletion.
- `OpenApiContractCoverageTest` green.

**App** (flutter_test, FakeApi):
- `progress_metrics` unit tests: same-day newest wins, change, latest, empty and single-point series.
- Repository: range → `from`; save invalidates.
- `ProgressPage`: disabled chips without data; range change reloads; summary text; < 2 points message; ⋮ only with `canEdit`; delete confirms.
- Dialog: comma decimal; empty → "Enter at least one value"; no future dates; server field errors on fields.
- `ProgressCard`: empty state, latest + change, Add hidden for a PAUSED coach.
- Navigation: client Progress destination; coach reaches the page from the client page.
- Romanian: decimal comma and new strings.

**Browser check by the user:** as the client add weekly weigh-ins (one back-dated), check chart and ranges, edit and delete own entries; as the coach add one, the client sees "by …"; pause the relationship → coach read-only; 390 px layout.

## 8. Delivery order

1. Contract (`openapi.yaml`) + regenerated client; `fl_chart` added to `pubspec.yaml`.
2. V13, entity, repository, schema tests.
3. `MeasurementService` + controller, error code, integration tests.
4. App: repository, `progress_metrics`, routes and client nav item.
5. App: Progress page (chart, history) and Add / Edit dialog.
6. App: Progress card on the profile page.
7. Browser check by the user, then verification notes.

Docs (this spec, domain model v0.17 with #41) are committed before Task 1.

## 9. Out of scope

- Progress photos, MinIO, signed URLs (dropped for now).
- Comparing two dates side by side; goal targets drawn on the chart; imperial units.
- Custom per-client fields.
- Notifications (slice 8); audit log events (2c).
- BMR / calorie calculations that read body fat (slice 7).
