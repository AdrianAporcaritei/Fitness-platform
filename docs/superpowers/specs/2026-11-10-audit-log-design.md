# Slice 2c – Audit Log: Design

**Date:** 2026-11-10
**Status:** design approved section by section; written spec awaiting review
**Scope:** sub-slice **2c** of slice 2 (`docs/domain-model.md` §11), after 2a (client profile) and 2b (progress measurements). An append-only `audit_log` written by the backend for access to and changes of a client's personal data, plus login and password events. **Backend only:** no endpoint, no `openapi.yaml` change, no Flutter change.
**Branch:** `feature/audit-log`, stacked on `feature/progress-tracking` (ea2746b). 2b is merged to master first; this branch is then rebased onto master.

---

## 1. Goal and success criteria

The platform stores health notes, body measurements and profile data. Today nothing records who read or changed them, or who tried to log in. 2c adds that trail so problems can be investigated later and the platform can show it tracks access to sensitive data. Nobody reads the trail in the app yet; a viewer (client or admin) can be added later on the same table.

Success:
- Every event in the catalog (§4) writes exactly one `audit_log` row with the right actor, subject, entity and details.
- A change and its audit row commit or roll back together; a failed login and a coach's read of health notes are recorded even though no data changes.
- The trail never stores health or personal values: only field names, status codes and reasons.
- Deleting a user keeps the rows and drops the link to the user (schema half of §8.2 step 4).
- No API or app change; `./mvnw test` is green.

## 2. Decisions

| # | Question | Decision |
|---|---|---|
| 1 | Who reads the trail | **Nobody in the app.** Backend trail only: no API, no UI. |
| 2 | Which events | **Sensitive client data + security:** a coach reading health notes (`ACCESS_MEDICAL_INFO`); create / update / delete of client profile, health notes, goals and measurements by anyone; login (success and failure); password change and reset; coach–client pause / resume / end. Workouts and plans are **not** audited. |
| 3 | What `details` holds | **Changed field names only** (`{"fields": [...]}`), plus status codes and reasons. Never old or new values. |
| 4 | Transactions | Data changes: the audit row is written **in the same transaction** (if the insert fails, the request fails). Failed logins and `ACCESS_MEDICAL_INFO`: written in **their own transaction** (`REQUIRES_NEW`), so they survive the request's rollback. |
| 5 | Account deletion | **Anonymize through the schema:** `actor_user_id` and `subject_user_id` are FKs to `app_user` with `ON DELETE SET NULL`. Slice 4 adds one `UPDATE` that clears `ip_address` on the deleted user's rows in the same deletion transaction. No anonymize method is built in 2c. |
| A | Approach | **Explicit calls:** an `AuditLog` service in `common/audit/`, called from each feature service at the point where it already knows actor, subject and changed fields. Rejected: an AOP annotation (cannot derive subject and fields; failed login is an exception path) and Hibernate Envers / entity listeners (no reads or logins, stores full values, new dependency). |

## 3. Data model

### 3.1 Migration `V14__audit_log.sql`

```sql
CREATE TABLE audit_log (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    actor_user_id   uuid REFERENCES app_user (id) ON DELETE SET NULL,
    action          varchar(32) NOT NULL,
    entity_type     varchar(32) NOT NULL,
    entity_id       uuid,
    subject_user_id uuid REFERENCES app_user (id) ON DELETE SET NULL,
    ip_address      inet,
    details         jsonb,
    occurred_at     timestamptz NOT NULL,
    CONSTRAINT ck_audit_action CHECK (action IN
        ('CREATE', 'UPDATE', 'DELETE', 'LOGIN', 'LOGIN_FAILED', 'ACCESS_MEDICAL_INFO')),
    CONSTRAINT ck_audit_entity_type CHECK (entity_type IN
        ('app_user', 'client_profile', 'medical_info', 'goal', 'progress_measurement', 'coach_client'))
);

CREATE INDEX ix_audit_log_subject ON audit_log (subject_user_id, occurred_at);
CREATE INDEX ix_audit_log_actor ON audit_log (actor_user_id);
```

### 3.2 Columns

- `actor_user_id`: the user who performed the action. Null for a failed login (nobody authenticated).
- `subject_user_id`: the user whose data was touched: the client for client data and relationships, the account itself for login and password events. Null for a failed login with an unknown email.
- `entity_type`: the table name, matching the domain model. `entity_id`: the row id, or null when there is no single row (a list read, a failed login with an unknown email).
- `action`: the domain list plus `LOGIN_FAILED`. `EXPORT` stays out of the CHECK until something produces it.
- `ip_address`: the request's address (`ClientIp`), null when there is no request.
- `details`: one of the shapes below, or null.

| Shape | Used by |
|---|---|
| `{"fields": ["weightKg", "notes"]}` | `UPDATE` on client data |
| `{"from": "ACTIVE", "to": "PAUSED"}` | `UPDATE` on `coach_client` |
| `{"reason": "INVALID_CREDENTIALS"}` or `{"reason": "ACCOUNT_SUSPENDED"}` | `LOGIN_FAILED` |
| `{"fields": ["password"], "kind": "CHANGE"}` or `"kind": "RESET"` | `UPDATE` on `app_user` |
| `{"count": 3}` | `ACCESS_MEDICAL_INFO` (number of notes returned) |

Field names are the API's camelCase names. A failed login never stores the typed email: for an unknown email it may belong to someone who is not a user.

### 3.3 No JPA entity

The app only inserts into `audit_log`, so the table has no JPA entity. A JDBC writer (`NamedParameterJdbcTemplate`, as `CalendarQuery`) inserts with `CAST(:ip AS inet)` and `CAST(:details AS jsonb)`. Tests read the table the same way. Append-only means there is no update or delete path in the code; the only exception will be slice 4's `ip_address` cleanup.

### 3.4 Domain model v0.18 (decision #42)

- `audit_log`: `subject_user_id` gets an FK; both FKs `ON DELETE SET NULL`; `LOGIN_FAILED` added; `entity_type` is a fixed list of table names; `details` holds field names, status codes and reasons, never values.
- §8.2 step 4: rows are kept with `actor_user_id` / `subject_user_id` set to null by the FKs, and `ip_address` is cleared in the deletion transaction.
- §9 decision #42 summarizes 2c.

## 4. Events

### 4.1 Catalog

| Service method | action | entity_type / entity_id | subject | details | Transaction |
|---|---|---|---|---|---|
| `HealthNoteService.list`, caller is a **coach** | `ACCESS_MEDICAL_INFO` | `medical_info` / null | client | `{"count"}` | own |
| `HealthNoteService.create` | `CREATE` | `medical_info` / note | client | null | same |
| `HealthNoteService.update` | `UPDATE` | `medical_info` / note | client | `{"fields"}` | same |
| `HealthNoteService.setActive` | `UPDATE` | `medical_info` / note | client | `{"fields": ["active"]}` or `[]` | same |
| `ClientProfileService.save` | `CREATE` or `UPDATE` (from `created`) | `client_profile` / profile | client | `UPDATE` → `{"fields"}` | same |
| `GoalService.create` | `CREATE` | `goal` / goal | client | null | same |
| `GoalService.update` | `UPDATE` | `goal` / goal | client | `{"fields"}` | same |
| `GoalService.close` | `UPDATE` | `goal` / goal | client | `{"fields": ["status"]}` | same |
| `MeasurementService.create` | `CREATE` | `progress_measurement` / measurement | client | null | same |
| `MeasurementService.update` | `UPDATE` | `progress_measurement` / measurement | client | `{"fields"}` | same |
| `MeasurementService.delete` | `DELETE` | `progress_measurement` / measurement | client | null | same |
| `RelationshipService.changeStatus` (coach: pause / resume / end) | `UPDATE` | `coach_client` / relationship | client | `{"from", "to"}` | same |
| `RelationshipService.leave` (client ends) | `UPDATE` | `coach_client` / relationship | client | `{"from", "to": "ENDED"}` | same |
| `AuthService.login`, success | `LOGIN` | `app_user` / user | user | null | same |
| `AuthService.login`, bad password / suspended | `LOGIN_FAILED` | `app_user` / user | user | `{"reason"}` | own |
| `AuthService.login`, unknown email | `LOGIN_FAILED` | `app_user` / null | null | `{"reason": "INVALID_CREDENTIALS"}` | own |
| `AccountService.changePassword` | `UPDATE` | `app_user` / user | user | `{"fields": ["password"], "kind": "CHANGE"}` | same |
| `AccountService.confirmPasswordReset` | `UPDATE` | `app_user` / user | user | `{"fields": ["password"], "kind": "RESET"}` | same |

### 4.2 Rules

- **Actor:** the authenticated `CurrentUser`. A password reset has no session: the actor is the account itself (the token proves it). A failed login has no actor.
- **Own reads are not logged:** a client listing their own health notes writes nothing. Only a coach's read is `ACCESS_MEDICAL_INFO`. One row per list call, no deduplication.
- **Changed fields:** before applying the request, the service compares the entity's current values with the request and lists the API names that differ (`ChangedFields`). An `UPDATE` that changes nothing is still logged with `{"fields": []}`: the attempt itself is information.
- **Rejected requests write nothing:** a 404 from `ClientAccessPolicy`, a validation error, `NOT_AUTHOR`, `RELATIONSHIP_NOT_ACTIVE` or any other error before the change means no row (the same-transaction row rolls back with the request). Exception: `LOGIN_FAILED`, by design. A login rejected by the rate limiter (429) writes nothing: the attempt never reaches the password check, and logging it would let a flood of requests flood the table.
- **Transactions:**
  - `AuditLog.record(...)` uses `Propagation.MANDATORY`: called outside a transaction it throws, so a missing `@Transactional` is caught by tests.
  - `AuditLog.recordIndependently(...)` runs the insert in a `REQUIRES_NEW` `TransactionTemplate`. If the insert fails, the error is logged (`WARN`, without details) and swallowed: a read or a rejected login must not become a 500 because of auditing. It works inside a read-only outer transaction (`HealthNoteService.list`). Callers write independent rows after their own transaction has ended (login and the health-note list run their work in a `TransactionTemplate` first), so a request never holds two pool connections at once.
- **IP:** from the current HTTP request via `RequestContextHolder` and `ClientIp`; null outside a request. Same proxy caveat as open question #6.
- **Out of scope:** registration, logout, refresh, `PATCH /me`, email verification, invites, `coach-link`, workouts, plans, exercises, bookings.

## 5. Code

### 5.1 `common/audit/`

Cross-feature infrastructure, like `common/mail`.

- `AuditAction` (enum): `CREATE`, `UPDATE`, `DELETE`, `LOGIN`, `LOGIN_FAILED`, `ACCESS_MEDICAL_INFO`.
- `AuditEntityType` (enum): `APP_USER`, `CLIENT_PROFILE`, `MEDICAL_INFO`, `GOAL`, `PROGRESS_MEASUREMENT`, `COACH_CLIENT`, each with its table name as the stored value.
- `AuditEvent` (record): `action`, `entityType`, `entityId`, `subjectUserId`, `details` (`Map<String, Object>`, may be null), with static factories (`created(...)`, `updated(..., fields)`, `deleted(...)`, …) so a call site is one line.
- `AuditLog` (service): `record(UUID actorId, AuditEvent event)` and `recordIndependently(UUID actorId, AuditEvent event)`. Fills in `occurred_at` from the `Clock` bean and the IP from the current request.
- `AuditLogWriter` (JDBC insert): serializes `details` with the application's Jackson `JsonMapper`.
- `ChangedFields` (util): `ChangedFields.start().compare("weightKg", old, new)….names()`. Equality is null-safe; `BigDecimal` compares by value (`compareTo`), so `81.0` and `81.00` are equal; other types use `equals`.

### 5.2 Feature changes

Call sites from §4.1 in seven services: `HealthNoteService`, `ClientProfileService`, `GoalService`, `MeasurementService` (profile), `RelationshipService` (client), `AuthService` and `AccountService` (auth). Each service computes changed fields from the entity it already loads, so there are no extra queries. In `AuthService.login`, the failure branches call `recordIndependently` before throwing.

No controller, DTO, `openapi.yaml` or Flutter change.

## 6. Testing

JUnit 5 + Testcontainers. Feature tests go through the real HTTP endpoints and read `audit_log` with JDBC.

- **Unit, `ChangedFieldsTest`:** equal / different values, nulls on either side, `BigDecimal` scale, enums, dates, no changes → empty list.
- **`AuditLogIT` (common):**
  - `record` without a transaction throws.
  - `recordIndependently` keeps its row when the outer transaction rolls back.
  - `occurred_at` comes from the clock; the IP is filled inside a request and null outside one.
  - The CHECK constraints reject an unknown action / entity type.
  - Deleting an `app_user` (plain SQL) keeps its rows with `actor_user_id` / `subject_user_id` null.
- **Feature ITs** (extend the existing ones):
  - Health notes: a coach's list → one `ACCESS_MEDICAL_INFO` row with `count`; the client's own list → none; an `ENDED` coach (404) → none; create / update / setActive rows with fields; `NOT_AUTHOR` → none.
  - Profile: first save → `CREATE`; second save → `UPDATE` with exactly the changed fields; validation error → none.
  - Goals and measurements: create / update / close / delete rows with actor, subject and fields; a rejected write → none.
  - Relationships: pause, resume, end (coach) and leave (client) → `{"from", "to"}`.
  - Login: success → `LOGIN`; bad password → `LOGIN_FAILED` with the subject and `INVALID_CREDENTIALS`; suspended → `ACCOUNT_SUSPENDED`; unknown email → subject and entity null, and the email appears nowhere in the row.
  - Password: change → `kind: CHANGE`; reset confirm → `kind: RESET`; a wrong current password → none.

## 7. Done when

- `V14__audit_log.sql` is applied and every event in §4.1 is written and tested.
- `./mvnw test` is green.
- Domain model v0.18 with decision #42 is committed.
- `openapi.yaml` and `app/` are unchanged.

## 8. Not in this slice

- Any reader of the trail (API, client view, admin view).
- `EXPORT` events (no export exists yet).
- Retention or archiving of old rows.
- The `ip_address` cleanup on account deletion (slice 4, §8.2).
- Auditing workouts, plans, exercises, bookings, invites and other account actions.
