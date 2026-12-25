# Ana Fit Lab

Platform where coaches manage clients: workout plans, meal plans, food diary, progress tracking, calendar, real-time chat.
Web first (Flutter web), then iOS and Android from the same Flutter codebase.

## Source of truth
- Domain model: `docs/domain-model.md` (read it before touching any entity). Do not change entities or relations without proposing the change to me first and updating that document.
- API contract: `docs/api/openapi.yaml`. Define or update the endpoint here BEFORE implementing it.

## Stack
- Backend (`backend/`): Java 21, Spring Boot 4 (4.1.1), Spring Security (JWT), Spring Data JPA, PostgreSQL, Flyway, Spring WebSocket (STOMP), springdoc-openapi
- Frontend (`app/`): Flutter (web first), Riverpod, go_router, API client generated from `openapi.yaml`
- Tests: JUnit 5 + Testcontainers (backend), flutter_test (frontend)
- Local infra: `docker-compose.yml` (PostgreSQL, Mailpit; MinIO for progress photos is added from slice 2)
- Dependencies beyond the Initializr set: `spring-boot-starter-validation` (DTO validation), `spring-boot-starter-mail` (verification/reset emails), springdoc-openapi 3.x (Swagger UI for the hand-written contract)
- Frontend dependencies beyond the stack: `dio` (HTTP client, interceptors for auth/refresh), `retrofit` + `freezed` + `json_serializable` (generated API client and models), `swagger_parser` (generates the client from `openapi.yaml`), `build_runner` + `retrofit_generator` (run the code generators), `flutter_secure_storage` (refresh token persistence), `shared_preferences` (language choice), `flutter_web_plugins` (Flutter SDK, path URLs without `#/`), `qr` (computes the QR code of the two-factor key on the device, so the key never goes to another service)

## Repo layout
```
backend/   Spring Boot app (package by feature: auth, client, workout, nutrition, calendar, messaging, admin)
app/       Flutter app (organized by feature, not by layer)
docs/      domain-model.md, api/openapi.yaml, deployment.md
deploy/    production images, compose file, backups, release script
```

Inside each backend feature package, classes are grouped by layer:
```
<feature>/
  controller/  REST controllers (DTOs only, no business logic)
  service/     business logic, plus the small value records services pass around
  repository/  Spring Data repositories and hand-written (JDBC) queries
  entity/      JPA entities and the enums stored in their columns
  dto/         request/response records and API-only enums
  config/      @ConfigurationProperties and startup runners (only when needed)
  util/        stateless helpers (only when needed)
```
`common/` holds cross-feature infrastructure (security, errors, mail, rate limiting, validation). Backend tests stay in the feature package (`<feature>/`), not per layer.

## Rules
- `app/lib/core/api/generated/` and `app/lib/core/l10n/app_localizations*.dart` are generated and committed: never hand-edit or reformat them.
- Schema changes ONLY through Flyway migrations (`backend/src/main/resources/db/migration`, `V<n>__description.sql`). `spring.jpa.hibernate.ddl-auto=validate`. Never edit an already-applied migration; add a new one.
- Layers: Controller -> Service -> Repository. No business logic in controllers. Controllers use DTOs, never JPA entities.
- IDs are UUIDs. Timestamps (moments something happened, e.g. `created_at`, `completed_at`) are `timestamptz` in UTC. Planned calendar values are stored without a timezone: `date` for a day, `time` for the client's wall-clock time (decision #37). Units in the DB are metric (kg, cm, g, kcal).
- The `user` table is named `app_user` (reserved word in PostgreSQL).
- Enums are `varchar` + CHECK constraints, not native Postgres enums.
- Every new endpoint ships with integration tests (Testcontainers). Formula/calculation code also needs unit tests.
- Commit after each working feature, with a clear message. Keep changes small and focused.

## Business rules (do not break)
- Roles: `COACH`, `CLIENT`, `ADMIN`. One role per user.
- A client has exactly ONE current coach (partial unique index on `coach_client`).
- Authorization: a coach can access only the data of clients linked to them through an active `coach_client`. A `PAUSED` relationship is read-only for the coach (decision #31); `ENDED` gives no access. Use `ClientAccessPolicy` (read vs write checks), and answer 404 when access fails. A client can access only their own data. ADMIN does NOT see client data (photos, measurements, messages).
- The admin area (decision #61) shows only account data (name, email, status, dates, who coaches whom). A suspended account loses access at once (checked in the `JwtDecoder`).
- Two-factor login (decision #63) applies to any account with an enabled `user_two_factor` row, whatever its role; only managing it is ADMIN-only. Every check goes through `TwoFactorService` (password first, then the code; each code works once), and a key or code is never logged, audited or emailed. The right password without a completed second step is reported to the owner by email after 10 minutes, at most once a day (decision #64, `PasswordWarnings`).
- Account profile (decision #65): the avatar is a key of an icon bundled in the app (`app/assets/avatars/`, listed in `core/avatars.dart`); unknown keys show initials. An email change applies only once confirmed from the new address, and a password change or reset cancels it. ADMIN accounts cannot use it.
- Plans: a template (`is_template = true`) is deep-copied per client and then edited. Editing the copy never changes the template.
- Workouts come in three kinds in the same `workout` table: library (coach's reusable workout, no client), booking (a client's deep copy of a library workout on a `scheduled_date`, decision #36) and plan workout (`workout_plan_id`, slice 3b-2). A client plan (`workout_plan.client_id` set, slice 3b-3, decision #39) is a dated deep copy of a template: its workouts also carry `client_id` + `scheduled_date = start_date + day_index`, show in the calendar like bookings, and only PLANNED ones can change. Library endpoints never see bookings or plan workouts, and vice versa. Booking and editing a booking need an ACTIVE relationship; PAUSED clients' bookings are read-only.
- Calendar: the coach's calendar reads workouts from `workout.scheduled_date` (+ optional `start_time` / `duration_minutes`); workouts are never `calendar_event` rows. A booking time is the client's wall-clock time, optional (both fields or neither), duration 5–600 min, must end by 24:00; overlapping bookings are allowed (decision #37). `calendar_event` is for appointments, blocked time and reminders (slice 8).
- Immutability: a `workout` with status `COMPLETED` or `SKIPPED` (and its exercises and sets) can never be modified (only a one-time star rating can be added to a COMPLETED one). The coach changes only PLANNED workouts; from IN_PROGRESS on the workout belongs to the client (decision #40). Plan edits affect only PLANNED/future workouts. Enforce in the service layer and test it.
- Recipes in meal plans: when a recipe is placed in a meal, its ingredients are COPIED into `meal_recipe_ingredient`. The client may remove, change grams, or add ingredients. The original recipe stays unchanged. The coach can see the changes (no approval needed) and gets a `RECIPE_CUSTOMIZED` notification.
- Nutrition: macros only (kcal, protein, carbs, fat). Food diary entries store a nutrient SNAPSHOT at logging time.
- BMR formulas: all supported, chosen per client (`client_profile.bmr_formula`). Katch-McArdle and Cunningham require body fat %; return a clear validation error if it is missing.
- Barcode flow: local lookup -> external source (Open Food Facts) -> manual entry. Imported items get `source = IMPORT`.
- Feedback: only the client rates a COMPLETED workout, 1-5 stars, one per workout.
- Chat: WebSocket (STOMP). Verify JWT at handshake and verify `coach_client` membership on every subscribe/send. Persist the message before delivering it.
  Deliberate exceptions (decision #56): an `ENDED` conversation stays readable to both its coach and client, but nobody can send in it. The socket only receives: SEND is refused, messages go through REST, and a user may subscribe only to their own `/user/queue/chat` and `/user/queue/notifications`, so membership is enforced by REST and by the per-user queue.
- Languages: Romanian and English. UI strings go through localization files. Global foods/exercises use translation tables (`*_translation`).
- Account deletion: when a client deletes their account, or an ADMIN deletes it (decision #62), ALL their data is permanently deleted (see section 8.2 of the domain model), including progress photos in storage. No soft delete for client data.
- Every new FK to `app_user` (directly or via a client-owned parent) is `ON DELETE CASCADE` or `SET NULL`; `UserForeignKeyGuardTest` enforces it.
- Progress photos: private storage, served only through short-lived signed URLs.

## Commands
- Start DB/storage: `docker compose up -d`
- Run backend: `cd backend && ./mvnw spring-boot:run -Dspring-boot.run.profiles=local`
- Backend tests: `cd backend && ./mvnw test`
- Run Flutter web: `cd app && flutter run -d web-server --web-port 5173` (open http://localhost:5173 in the Windows browser; optional `--dart-define=API_BASE_URL=…`, default http://localhost:8080/api/v1)
- Regenerate API client (after changing `docs/api/openapi.yaml`): `cd app && dart run swagger_parser && dart run build_runner build -d`
- Flutter tests: `cd app && flutter test`
- Deploy, rollback, backups, local rehearsal of the production stack: `docs/deployment.md`

## How I want you to work
- For any non-trivial task, propose a short plan first and wait for my approval before writing code.
- If something in the domain model is ambiguous or conflicts with the task, ask me instead of guessing.
- Do not add dependencies without telling me why.
