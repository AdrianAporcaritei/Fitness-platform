# Coach Weekly Reviews Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A coach writes one review per client per calendar week (1–5 stars + message); coach and client see it on a card and a list page.

**Architecture:** Contract first. A new backend package `review/` (entity `WeeklyReview`, migration V23, pure `ReviewWeeks` rules, service with `ClientAccessPolicy`, CRUD controller under `/clients/{clientId}/weekly-reviews`). The app gets `features/reviews/` (repository, providers, week label, shared widgets, dialog, list page) placed on the coach's client page and the client's Home, plus two routes.

**Tech Stack:** Java 21, Spring Boot 4, Spring Data JPA, Flyway, JUnit 5 + Testcontainers; Flutter, Riverpod, go_router, generated client (swagger_parser + retrofit + freezed), flutter_test.

**Spec:** `docs/superpowers/specs/2026-12-15-weekly-reviews-design.md`

## Global Constraints

- Contract first: paths and schemas land in `docs/api/openapi.yaml` before backend or app code (Task 1).
- `app/lib/core/api/generated/` and `app/lib/core/l10n/app_localizations*.dart` are generated: regenerate (`dart run swagger_parser && dart run build_runner build -d`; `flutter gen-l10n`), never hand-edit or format them.
- Schema only through `V23__weekly_review.sql`; `ddl-auto=validate`. No new dependency.
- Controller → Service → Repository; controllers use DTOs only.
- Access: read = `policy.requireReadAccess`; write = `policy.requireWriteAccess` **and** caller role `COACH`, else 404 `CLIENT_NOT_FOUND`. A review that is missing, belongs to another client, or whose `coach_id` ≠ caller is 404 `WEEKLY_REVIEW_NOT_FOUND` (not 403 `NOT_AUTHOR` as measurements do — the spec says 404).
- Week rules, in this order: not a Monday → 400 `WEEK_NOT_MONDAY`; `weekStart > currentWeekStart` → 400 `WEEK_IN_FUTURE`; `weekStart < firstWeekStart` → 400 `WEEK_BEFORE_RELATIONSHIP`; duplicate `(client, coach, week)` → 409 `WEEKLY_REVIEW_EXISTS` with property `existingId`.
- `currentWeekStart` = Monday of `ClientToday.of(clientId)`. `firstWeekStart` = Monday of the current relationship's `started_at` converted to a date in the client's zone (`ClientToday.zoneOf`).
- `rating` 1–5 required; `message` trimmed, 1–2000 chars after trim, required.
- Not audited. No dashboard change.
- App styling from the theme pass only: `AppCard`, `StatusBadge`, `Theme.of(context).textTheme` roles, `AppTokens` colours; no hand-built `fontSize`, no raw `SnackBar(`.
- Every new UI string in both `app/lib/core/l10n/app_en.arb` and `app_ro.arb`; counts use ICU plurals (ro: `=1`, `few`, `other`).
- Git: stage named files only; never `git add -A` / `git add .`. Never stage `app/test/core/validation/validators_test.dart`, `backend/src/main/java/com/anafitlab/backend/workout/dto/ScheduledWorkoutRequest.java` or anything under `docs/design/` (the user's). Commit trailer: `Co-Authored-By: <your model> <noreply@anthropic.com>`.

## Plan decisions (spec amendments, applied to the spec in Task 1)

- The page follows the existing paged shape (`ClientWorkoutPage`): `{ items, page, size, totalItems, totalPages, currentWeekStart, firstWeekStart }` — `totalItems`/`totalPages` instead of the spec's `totalElements`.
- New `firstWeekStart` (date, nullable): the Monday of the week the current relationship started, in the client's zone; null when the client has no current relationship. The week picker needs it to offer only weeks within the relationship (spec: "last 12 started weeks within the relationship"); the app has no other way to know `started_at`.
- `coach` reuses the existing `Author` schema (`id, firstName, lastName, role`) instead of a new `{id, name}`; the backend reuses `AuthorLookup`.
- `existingId` is an optional property on the shared `Problem` schema ("present for `WEEKLY_REVIEW_EXISTS`"); backend: `WeeklyReviewExistsException extends ApiException` and `GlobalExceptionHandler` sets the property, like `RateLimitedException` sets `Retry-After`. App: `ApiError.existingId`.
- `coach_id` is `ON DELETE CASCADE` like every other `coach_id` column (coach account deletion does not exist yet).
- Routes: coach `/coach/clients/:clientId/reviews`, client `/reviews` (signed-in, client only, like `/progress`).

## Review Focus

1. A client in `Pacific/Auckland` on Monday morning local time (still Sunday in UTC): the current week is their week, so this Monday is allowed and next Monday is `WEEK_IN_FUTURE` — `weekUsesClientZone` (Task 3).
2. A relationship that started on a Wednesday: that week's Monday is allowed (the week overlaps), the Monday before is `WEEK_BEFORE_RELATIONSHIP` — `ReviewWeeksTest.firstWeekIsTheStartWeek` (Task 2) and `weekBeforeRelationshipRejected` (Task 3).
3. A message of only spaces, or 2001 chars after trimming leading/trailing spaces, is 400; 2000 chars plus surrounding spaces is saved trimmed — `messageTrimmedAndBounded` (Task 3).
4. Client changed coach: the new coach sees the old coach's review with `canEdit = false`, PUT/DELETE on it are 404, and the new coach can still review the same week (own row) — `newCoachSeesButCannotEditOldReview` (Task 3).
5. A 409 on save must not lose what the coach typed: the dialog switches to editing the existing review and keeps the entered stars and message — `conflictSwitchesToEditKeepingInput` (Task 5).

---

### Task 1: Contract, domain model, spec amendments, generated client

**Files:**
- Modify: `docs/api/openapi.yaml` (4 operations, tag `reviews`; schemas; `Problem.existingId`)
- Modify: `docs/domain-model.md` (status line v0.30 with #54; `weekly_review` entity in §8; decision #54 after #53; §8.2 deletion list; §11 roadmap line)
- Modify: `docs/superpowers/specs/2026-12-15-weekly-reviews-design.md` (the plan decisions above)
- Regenerate: `app/lib/core/api/generated/**`

- [ ] **Step 1:** Paths under `/clients/{clientId}/weekly-reviews`: `listWeeklyReviews` (GET, `page` default 0 min 0, `size` default 20 min 1 max 100), `createWeeklyReview` (POST, 201), `/{id}`: `updateWeeklyReview` (PUT, 200), `deleteWeeklyReview` (DELETE, 204). Responses: 400 `Problem` (validation, `WEEK_NOT_MONDAY`, `WEEK_IN_FUTURE`, `WEEK_BEFORE_RELATIONSHIP`), 404 `Problem` (`CLIENT_NOT_FOUND`, `WEEKLY_REVIEW_NOT_FOUND`), 409 `Problem` on POST (`WEEKLY_REVIEW_EXISTS` with `existingId`). Descriptions state the access rules from the spec.
- [ ] **Step 2:** Schemas: `WeeklyReview` (`id` uuid, `weekStart` date, `rating` int 1–5, `message` string, `coach` `$ref Author`, `createdAt`/`updatedAt` date-time, `canEdit` boolean; all required); `WeeklyReviewPage` (`items`, `page`, `size`, `totalItems`, `totalPages`, `currentWeekStart` date, `firstWeekStart` date nullable; all required); `CreateWeeklyReviewRequest` (`weekStart`, `rating` min 1 max 5, `message` minLength 1 maxLength 2000; all required); `UpdateWeeklyReviewRequest` (`rating`, `message`; same bounds). `Problem`: optional `existingId` uuid.
- [ ] **Step 3:** Domain model (Romanian, like the rest): `### weekly_review *(review-ul săptămânal al coach-ului)*` in §8 with the columns of spec "Backend" and the rules; decision #54 row summarising the spec's Rules section; #13 untouched; add `weekly_review` to the §8.2 deletion list; status line → v0.30 listing #54; §11 roadmap line for weekly reviews.
- [ ] **Step 4:** Spec: apply the six plan decisions (API section and App routes).
- [ ] **Step 5:** `cd app && dart run swagger_parser && dart run build_runner build -d`. Expected: `WeeklyReview`, `WeeklyReviewPage`, the two requests and the four client methods generated; `flutter analyze` clean.
- [ ] **Step 6:** Commit the three docs and the changed generated files: `feat(api): weekly reviews contract`.

### Task 2: Migration, entity, repository, week rules

**Files:**
- Create: `backend/src/main/resources/db/migration/V23__weekly_review.sql`
- Create: `backend/src/main/java/com/anafitlab/backend/review/entity/WeeklyReview.java`
- Create: `backend/src/main/java/com/anafitlab/backend/review/repository/WeeklyReviewRepository.java`
- Create: `backend/src/main/java/com/anafitlab/backend/review/service/ReviewWeeks.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/profile/service/ClientToday.java` (add `zoneOf`)
- Test: `backend/src/test/java/com/anafitlab/backend/review/ReviewWeeksTest.java`

**Interfaces:**
- Produces: `WeeklyReview` (JPA, hand-written accessors — no Lombok; `id`, `clientId`, `coachId`, `weekStart` `LocalDate`, `rating` `short`/`int`, `message`, `createdAt`, `updatedAt` `Instant`).
- Produces: `WeeklyReviewRepository extends JpaRepository<WeeklyReview, UUID>` with `Page<WeeklyReview> findByClientIdOrderByWeekStartDescCreatedAtDesc(UUID clientId, Pageable p)`, `Optional<WeeklyReview> findByIdAndClientId(UUID id, UUID clientId)`, `Optional<WeeklyReview> findByClientIdAndCoachIdAndWeekStart(UUID clientId, UUID coachId, LocalDate weekStart)`.
- Produces: `ReviewWeeks` (pure, static): `LocalDate monday(LocalDate day)`; `LocalDate firstWeekStart(Instant startedAt, ZoneId zone)`; `void check(LocalDate weekStart, LocalDate currentWeekStart, LocalDate firstWeekStart)` throwing `ApiException(BAD_REQUEST, <code>)` with the codes and order of Global Constraints.
- Produces: `ClientToday.zoneOf(UUID clientId) -> ZoneId` (UTC when unknown/invalid; `of` and `ofZone` keep their behaviour).

- [ ] **Step 1: Failing unit tests** in `ReviewWeeksTest`: `mondayOfEveryWeekday` (Mon 2026-12-14 … Sun 2026-12-20 → 2026-12-14); `firstWeekIsTheStartWeek` (`startedAt` 2026-12-09T10:00Z (Wed), zone UTC → 2026-12-07; same instant in `Pacific/Auckland` → still 2026-12-07; `2026-12-13T23:30Z` in `Pacific/Auckland` (Mon 14 local) → 2026-12-14); `checkOrder` (Tuesday → `WEEK_NOT_MONDAY` even when also future; next Monday → `WEEK_IN_FUTURE`; Monday before `firstWeekStart` → `WEEK_BEFORE_RELATIONSHIP`; `weekStart == currentWeekStart` and `== firstWeekStart` pass).
- [ ] **Step 2:** `cd backend && ./mvnw test -Dtest=ReviewWeeksTest` → fails to compile.
- [ ] **Step 3:** Migration exactly as the spec's "Backend" section, plus `coach_id ... ON DELETE CASCADE`, constraint names `uq_weekly_review_client_coach_week`, `ck_weekly_review_monday`, `ck_weekly_review_rating`, `ck_weekly_review_message`, index `ix_weekly_review_client_week (client_id, week_start DESC, created_at DESC)`. Then entity, repository, `ReviewWeeks`, `ClientToday.zoneOf`.
- [ ] **Step 4:** `./mvnw test -Dtest=ReviewWeeksTest` → PASS; `./mvnw test -Dtest=MeasurementsTest` → PASS (Flyway applies V23 and Hibernate validates the entity).
- [ ] **Step 5:** Commit: `feat(review): weekly_review table and week rules`.

### Task 3: Service, controller, 409 with existingId

**Files:**
- Create: `backend/src/main/java/com/anafitlab/backend/review/dto/{WeeklyReviewResponse, WeeklyReviewPageResponse, CreateWeeklyReviewRequest, UpdateWeeklyReviewRequest}.java`
- Create: `backend/src/main/java/com/anafitlab/backend/review/service/{WeeklyReviewService, WeeklyReviewExistsException}.java`
- Create: `backend/src/main/java/com/anafitlab/backend/review/controller/WeeklyReviewController.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/common/error/GlobalExceptionHandler.java` (set `existingId`)
- Modify: `backend/src/main/resources/messages.properties`, `messages_ro.properties` (`error.WEEK_NOT_MONDAY`, `error.WEEK_IN_FUTURE`, `error.WEEK_BEFORE_RELATIONSHIP`, `error.WEEKLY_REVIEW_EXISTS`, `error.WEEKLY_REVIEW_NOT_FOUND`)
- Test: `backend/src/test/java/com/anafitlab/backend/review/WeeklyReviewsTest.java`

**Interfaces:**
- Consumes: Task 2's entity, repository, `ReviewWeeks`, `ClientToday.zoneOf`; `ClientAccessPolicy`, `AuthorLookup`, `CoachClientRepository.findCurrentByClientId`.
- Produces: `WeeklyReviewService.list(CurrentUser, UUID clientId, int page, int size)`, `create(CurrentUser, UUID, CreateWeeklyReviewRequest)`, `update(CurrentUser, UUID, UUID id, UpdateWeeklyReviewRequest)`, `delete(CurrentUser, UUID, UUID id)`; JSON as Task 1's schemas.

- [ ] **Step 1: Failing integration tests** (`IntegrationTestBase`, `TestFixtures`, `MutableClock` fixed at 2026-12-16T12:00Z, a Wednesday; relationships linked with `started_at` set explicitly where it matters):
  - `coachCreatesListsUpdatesDeletes` — POST 201 with trimmed message, `canEdit` true, `coach.firstName`; GET returns it with `currentWeekStart` 2026-12-14 and `firstWeekStart`; PUT changes rating/message and `updatedAt`; DELETE 204; GET empty.
  - `pausedCoachReadsOnly` — GET 200 with `canEdit` false; POST/PUT/DELETE 404 `CLIENT_NOT_FOUND`.
  - `endedCoachAndStrangersGet404` — ended coach, unrelated coach and ADMIN: GET 404.
  - `clientReadsOwnAndCannotWrite` — client GET 200 (`canEdit` false); POST 404; reviews remain visible after the relationship ends and with no coach.
  - `newCoachSeesButCannotEditOldReview` — Review Focus 4.
  - `weekRulesEnforced` — Tuesday → 400 `WEEK_NOT_MONDAY`; next Monday → 400 `WEEK_IN_FUTURE`; current week accepted.
  - `weekBeforeRelationshipRejected` — `started_at` Wed 2026-12-02: 2026-11-30 accepted, 2026-11-23 → 400 `WEEK_BEFORE_RELATIONSHIP`.
  - `weekUsesClientZone` — Review Focus 1 (client `timezone = Pacific/Auckland`, clock 2026-12-20T20:00Z = Mon 21 local: 2026-12-21 accepted, `currentWeekStart` 2026-12-21).
  - `duplicateIs409WithExistingId` — second POST same week → 409, `code` `WEEKLY_REVIEW_EXISTS`, `existingId` = first id.
  - `messageTrimmedAndBounded` — Review Focus 3; also rating 0 and 6 → 400.
  - `otherCoachesReviewNotFoundForWrite` — PUT/DELETE by a different coach, and with a mismatched `clientId` → 404 `WEEKLY_REVIEW_NOT_FOUND`.
  - `pagedNewestWeekFirst` — 3 reviews over 3 weeks, `size=2`: page 0 has the two newest weeks, `totalItems` 3, `totalPages` 2; `size=101` → 400.
  - `deletedClientCascades` — `fixtures.delete(client)` removes their reviews (repository count 0).
- [ ] **Step 2:** `./mvnw test -Dtest=WeeklyReviewsTest` → fails.
- [ ] **Step 3:** Implement. Controller like `MeasurementController` with page/size validation like `ClientWorkoutController`. Service: `@Transactional`; write path = `requireWriteAccess` + role check, `ReviewWeeks.check`, look up an existing row first → `WeeklyReviewExistsException(existingId)`; save with `saveAndFlush`, and catch `DataIntegrityViolationException` on the unique constraint → re-read and throw the same exception. `canEdit = coachId == caller && policy.canWrite(caller, clientId) && caller is COACH`. `firstWeekStart` from `findCurrentByClientId` (null when none).
- [ ] **Step 4:** `./mvnw test -Dtest=WeeklyReviewsTest` → PASS; then `./mvnw test` → all pass, 0 failures/errors.
- [ ] **Step 5:** Commit: `feat(review): weekly reviews API`.

### Task 4: App data layer, shared widgets, strings

**Files:**
- Create: `app/lib/features/reviews/reviews_repository.dart`
- Create: `app/lib/features/reviews/review_format.dart`
- Create: `app/lib/features/reviews/review_widgets.dart` (`ReviewStars`, `StarPicker`, `ReviewTile`)
- Modify: `app/lib/core/errors/api_error.dart` (`existingId`)
- Modify: `app/lib/core/l10n/app_en.arb`, `app_ro.arb`; regenerate l10n
- Modify: `app/test/support/fake_api.dart` (default `GET /clients/1111…/weekly-reviews` empty page), `app/test/support/fixtures.dart` (`weeklyReviewJson`, `weeklyReviewPageJson`)
- Test: `app/test/features/reviews/{reviews_repository_test, review_format_test, review_widgets_test}.dart`, `app/test/core/errors/api_error_test.dart` (extend or create)

**Interfaces:**
- Produces: `ReviewsRepository` (`list(clientId, {page = 0, size = 20}) -> Future<WeeklyReviewPage>`, `create`, `update`, `delete`; failures as `ApiError`), `reviewsRepositoryProvider`.
- Produces: `latestReviewProvider` — `FutureProvider.autoDispose.family<WeeklyReviewPage, String>` (size 1); `recentReviewsProvider` — same with size 50 (dialog); after any write `ref.invalidate` both.
- Produces: `String weekLabel(DateTime weekStart, String locale)` — en `8–14 Dec`, `29 Dec – 4 Jan` across months, `29 Dec 2025 – 4 Jan 2026` across years; ro the same order with Romanian month abbreviations (`intl` `DateFormat`).
- Produces: `ReviewStars(rating)` (read-only, semantics label "N of 5"), `StarPicker(value, onChanged)` (five tappable stars, 48 px targets), `ReviewTile(review, {showCoach, onEdit, onDelete})` (week label, stars, message, coach name when `showCoach`, menu only when callbacks given).
- Produces: `ApiError.existingId` (`String?`, read from the problem body).
- ARB keys (en / ro): `reviewsCardTitle` "Weekly reviews" / "Review-uri săptămânale"; `reviewsClientCardTitle` "Coach's review" / "Review-ul coach-ului"; `reviewsEmpty` "No reviews yet" / "Încă nu există review-uri"; `reviewsWrite` "Write review" / "Scrie review"; `reviewsSeeAll` "See all" / "Vezi tot"; `reviewsWeek` "Week" / "Săptămâna"; `reviewsReviewed` "reviewed" / "are review"; `reviewsRating` "Rating" / "Notă"; `reviewsMessage` "Message" / "Mesaj"; `reviewsEditTitle` "Edit review" / "Editează review-ul"; `reviewsNewTitle` "Weekly review" / "Review săptămânal"; `reviewsDelete` "Delete review?" / "Ștergi review-ul?"; `reviewsByCoach` "By {name}" / "De la {name}"; `reviewsStars` "{n} of 5" / "{n} din 5"; `reviewsExistsNotice` "This week already has your review; you are now editing it." / "Săptămâna are deja review-ul tău; acum îl editezi."; `error_WEEK_NOT_MONDAY`, `error_WEEK_IN_FUTURE`, `error_WEEK_BEFORE_RELATIONSHIP`, `error_WEEKLY_REVIEW_NOT_FOUND` (en/ro, same wording as the backend `messages*.properties`), added to `knownErrorCodes` and the switch in `app/lib/core/errors/error_messages.dart`; `reviewsLoadMore` "Load more" / "Încarcă mai multe".
- Modify (also): `app/lib/core/errors/error_messages.dart`.

- [ ] **Step 1: Failing tests:** `weekLabelFormats` (the three en shapes above + one ro); `apiErrorReadsExistingId`; `repositoryPassesPaging` (FakeApi records `page`/`size` query); `reviewTileShowsCoachOnlyWhenAsked`; `reviewTileMenuOnlyWithCallbacks`; `starPickerReportsTap` (tap 4th star → 4); `reviewTileLongMessageWrapsAt390`.
- [ ] **Step 2:** `cd app && flutter test test/features/reviews test/core/errors` → fail.
- [ ] **Step 3:** Implement; `flutter gen-l10n` after ARB edits.
- [ ] **Step 4:** Same command → PASS; `flutter analyze` clean.
- [ ] **Step 5:** Commit: `feat(app): weekly reviews data layer and widgets`.

### Task 5: Coach card, write/edit dialog, list page, route

**Files:**
- Create: `app/lib/features/reviews/weekly_reviews_card.dart` (`WeeklyReviewsCard(clientId, {required isCoach, required canWrite})`)
- Create: `app/lib/features/reviews/review_dialog.dart` (`showReviewDialog(context, ref, {clientId, WeeklyReview? editing})`)
- Create: `app/lib/features/reviews/weekly_reviews_page.dart` (`WeeklyReviewsPage(clientId, {required isCoach})`)
- Modify: `app/lib/features/client_profile/client_profile_page.dart` (card right after the overview card, coach only)
- Modify: `app/lib/core/routing/router.dart` (`Routes.coachClientReviews(clientId)` → `/coach/clients/$id/reviews`; `_coachClientPath` accepts `/reviews`; child route)
- Modify: `app/test/features/client_profile/client_test_support.dart` (`clientRoutes` registers an empty `weekly-reviews` page for `c1`)
- Test: `app/test/features/reviews/{weekly_reviews_card_test, review_dialog_test, weekly_reviews_page_test}.dart`

**Interfaces:**
- Consumes: Task 4's repository, providers, `weekLabel`, widgets, `ApiError.existingId`, ARB keys.
- Produces: `WeeklyReviewsCard`, `WeeklyReviewsPage` reused by Task 6 with `isCoach: false`.

Card: latest review via `latestReviewProvider` — week label, `ReviewStars`, message clamped to 3 lines, coach name only when `coach.id` is not the signed-in user (`authControllerProvider`); "Write review" only when `canWrite`; "See all" → `Routes.coachClientReviews`.

Dialog rules: week dropdown = Mondays from `currentWeekStart` back 11 weeks, dropping those before `firstWeekStart`, newest first; weeks with a `canEdit` review in `recentReviewsProvider` show `reviewsReviewed` and selecting one loads that review (edit mode). Default = `currentWeekStart − 7` if not reviewed by me and ≥ `firstWeekStart`; else the newest unreviewed week in the list; else `currentWeekStart`. Save disabled until a rating is picked and the trimmed message is non-empty; counter `n/2000`. On 409: switch to edit mode on `existingId`, show `reviewsExistsNotice`, keep the typed rating and message.

- [ ] **Step 1: Failing widget tests:** card — `emptyShowsNoReviewsAndWriteButton`, `latestShowsWeekStarsMessage`, `otherCoachNameShown` (`canEdit` false review by another coach), `noWriteButtonWhenPaused` (`canWrite` false); dialog — `defaultsToLastWeek`, `defaultsToNewestUnreviewedWhenLastWeekDone`, `weeksStopAtRelationshipStart`, `saveDisabledUntilValid`, `createsAndRefreshesCard`, `pickingReviewedWeekEdits` (PUT sent), `conflictSwitchesToEditKeepingInput` (Review Focus 5); page — `pagesNewestFirst` (a `reviewsLoadMore` button below the list while `page + 1 < totalPages` appends the next page), `menuOnlyWhenCanEdit`, `deleteAsksThenDeletes`; client page — `clientPageShowsReviewsCardAfterOverview`.
- [ ] **Step 2:** `flutter test test/features/reviews test/features/client_profile` → fail.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Same command → PASS; `flutter analyze` clean.
- [ ] **Step 5:** Commit: `feat(app): coach weekly reviews card, dialog and page`.

### Task 6: Client Home card and route

**Files:**
- Modify: `app/lib/features/client/home/client_home_page.dart` (card under `OverviewView`)
- Modify: `app/lib/core/routing/router.dart` (`Routes.reviews = '/reviews'` in `_signedInOnly`, `_known`, the client-only redirect list, and the client `ShellRoute` → `WeeklyReviewsPage(clientId: own id, isCoach: false)`)
- Test: `app/test/features/reviews/client_reviews_test.dart`

**Interfaces:**
- Consumes: Task 5's `WeeklyReviewsCard(isCoach: false, canWrite: false)`, `WeeklyReviewsPage(isCoach: false)`.

Client card: title `reviewsClientCardTitle`, coach name always shown, "See all" → `/reviews`; the whole card (including spacing) is absent while the page is loading or has no items.

- [ ] **Step 1: Failing tests:** `homeHidesCardWithoutReviews`, `homeShowsLatestReviewWithCoachName`, `seeAllOpensReadOnlyList` (no menu, no write button), `coachIsRedirectedAwayFromReviews` (`/reviews` as coach → dashboard).
- [ ] **Step 2:** `flutter test test/features/reviews/client_reviews_test.dart` → fail.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `flutter test` (whole suite) → all pass; `flutter analyze` clean.
- [ ] **Step 5:** Commit: `feat(app): client weekly review card and page`.

### Task 7: Final verification

- [ ] **Step 1:** `cd backend && ./mvnw test` → 0 failures/errors (record the count). `cd app && flutter analyze && flutter test` → no issues, all pass (record the count).
- [ ] **Step 2:** Browser check (local backend + `flutter run -d web-server --web-port 5173`), offered to the user: coach writes a review for last week, edits it, sees it on the card and the list; pauses the relationship and loses the write button; the client sees the card on Home and the read-only list; Romanian locale week labels.
- [ ] **Step 3:** Append verification notes (counts, browser results, rulings) to this plan and tick the boxes; commit `docs: weekly reviews verification notes`.
