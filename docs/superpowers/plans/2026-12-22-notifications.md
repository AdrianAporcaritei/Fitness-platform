# In-app Notifications Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Coaches and clients get in-app notifications (bell, list, live updates) for seven events of the other party, kept 90 days.

**Architecture:** A new backend feature package `notification` owns a JDBC-only `notification` table (no JPA entity: inserts are upserts, reads compute an `available` flag in SQL). Seven existing service methods call `NotificationService.notify(...)` inside their own transaction; an AFTER_COMMIT listener pushes events on `/user/queue/notifications` over the existing STOMP socket. The Flutter app extends the existing socket with a second subscription, adds a `NotificationSession` next to `ChatSession`, a bell in both shells and a notifications page.

**Tech Stack:** Spring Boot 4.1.1 / Java 21, PostgreSQL + Flyway, `JdbcClient`, STOMP; Flutter, Riverpod, go_router, generated retrofit client (swagger_parser).

**Spec:** `docs/superpowers/specs/2026-12-22-notifications-design.md`

## Global Constraints

- In-app only: `channel` CHECK allows only `IN_APP`. No email, push, preferences or delete endpoint.
- Type values (exact): `WORKOUT_COMPLETED`, `WORKOUT_SKIPPED`, `RECIPE_CUSTOMIZED`, `WORKOUT_ASSIGNED`, `MEAL_PLAN_ASSIGNED`, `WEEKLY_REVIEW_POSTED`, `NUTRITION_DAY_REVIEWED`. `WORKOUT_ASSIGNED.kind` is `PLAN` or `BOOKING`.
- `notify` runs inside the triggering transaction; live pushes only after commit; a failed push is logged and swallowed.
- Group keys (exact): `RECIPE_CUSTOMIZED:<clientId>:<yyyy-mm-dd of the edited meal>` (recipient the plan's coach) and `NUTRITION_DAY_REVIEWED:<clientId>:<yyyy-mm-dd reviewed>` (recipient the client). A repeat sets `payload`, `created_at = now`, `read_at = null`.
- `notify` writes nothing when recipient = actor.
- Retention: 90 days from `created_at`, daily job.
- `user_id` and `related_user_id` FK → `app_user` `ON DELETE CASCADE` (CLAUDE.md FK rule).
- Endpoints: COACH and CLIENT only (ADMIN 403, anonymous 401); list `size` default 20, max 50; 404 code `NOTIFICATION_NOT_FOUND`.
- Live events (exact `type` strings): `NOTIFICATION_CREATED {type, notification, unreadCount}`, `NOTIFICATIONS_READ {type, unreadCount}` on `/user/queue/notifications`.
- STOMP SUBSCRIBE allowed only to `/user/queue/chat` and `/user/queue/notifications`; SEND stays refused (#56).
- Contract first: `docs/api/openapi.yaml` before the controller; then regenerate the app client (`cd app && dart run swagger_parser && dart run build_runner build -d`); never hand-edit `app/lib/core/api/generated/` or `app_localizations*.dart`.
- Schema only via Flyway: new file `V26__notification.sql`.
- All new UI strings in `app_en.arb` and `app_ro.arb`.
- Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Planning deviations from the spec (ruled here, user can veto)

1. **Client page route is `/notifications`**, not `/client/notifications`: client routes in this app have no prefix (`/home`, `/meals`, `/reviews`). Coach page is `/coach/notifications`.
2. **"No longer available" is computed by the server**, as `available: boolean` on every list item, instead of the app noticing a failed target load (each target screen handles its own 404, and the list cannot observe it). Rules in Task 2. Same visible result: an unavailable row shows "This item is no longer available" and tapping it only marks it read.
3. **One flat Java record `NotificationPayload` with one static factory per type** (instead of one record per type): the factories guarantee each type's fields; the JSON and the contract stay the flat object the spec defines.
4. **The OpenAPI schema is named `AppNotification`**, not `Notification`, so the generated Dart class does not clash with Flutter's `Notification`.

## Review Focus

1. A grouped notification re-surfacing must move to the top of an already-loaded list (not duplicate) and bump the badge exactly once. Pinned in Task 6 (`createdEventForLoadedIdMovesRowToTop`).
2. Coach notifications about a client after the relationship ended or the coach changed must be `available = false`, while the client's own notifications stay available after `ENDED`. Pinned in Task 2 (`availabilityFollowsRelationship`).
3. Day feedback runs in its own retry transactions (`NutritionDayReviewService.set` is not `@Transactional`): the notification must be written inside the same `writes.execute` lambda, so a lost race leaves exactly one row. Pinned in Task 5 (`daySetTwiceGivesOneUnreadRow`).
4. A trigger action that fails (validation, conflict) must leave no notification. Pinned in Task 4 (`finishWithoutSetsWritesNothing`) and Task 5 (`duplicateWeeklyReviewWritesNothingNew`).
5. The live socket must keep chat working when the notification subscription is added (both subscriptions on one connection, each reconnect resubscribes both). Pinned in Task 3 (`sessionCanSubscribeToBothQueues`) and Task 6 (`parseNotificationEvent` tests + existing chat socket tests still pass).

---

### Task 1: Notification table, `notify`, cleanup

**Files:**
- Create: `backend/src/main/resources/db/migration/V26__notification.sql`
- Create: `backend/src/main/java/com/anafitlab/backend/notification/dto/NotificationType.java` (enum, the seven values)
- Create: `backend/src/main/java/com/anafitlab/backend/notification/dto/NotificationPayload.java`
- Create: `backend/src/main/java/com/anafitlab/backend/notification/repository/NotificationQueries.java`
- Create: `backend/src/main/java/com/anafitlab/backend/notification/service/NotificationService.java`
- Create: `backend/src/main/java/com/anafitlab/backend/notification/service/NotificationCreated.java`
- Create: `backend/src/main/java/com/anafitlab/backend/notification/service/NotificationCleanup.java`
- Test: `backend/src/test/java/com/anafitlab/backend/notification/NotificationServiceTest.java`
- Test: `backend/src/test/java/com/anafitlab/backend/auth/AccountDeletionTest.java` (one added test)

**Interfaces:**
- Produces:
  - `enum NotificationType { WORKOUT_COMPLETED, WORKOUT_SKIPPED, RECIPE_CUSTOMIZED, WORKOUT_ASSIGNED, MEAL_PLAN_ASSIGNED, WEEKLY_REVIEW_POSTED, NUTRITION_DAY_REVIEWED }`
  - `record NotificationPayload(String kind, UUID workoutId, String workoutName, Integer stars, UUID planId, String planName, LocalDate startDate, LocalDate date, LocalDate weekStart, UUID reviewId)`, serialised with null fields omitted, with factories: `workoutCompleted(UUID workoutId, String workoutName, Integer stars)`, `workoutSkipped(UUID workoutId, String workoutName)`, `recipeCustomized(LocalDate date)`, `workoutPlanAssigned(UUID planId, String planName, LocalDate startDate)` (kind `PLAN`), `workoutBooked(UUID workoutId, String workoutName, LocalDate date)` (kind `BOOKING`), `mealPlanAssigned(UUID planId, String planName, LocalDate startDate)`, `weeklyReviewPosted(UUID reviewId, LocalDate weekStart)`, `nutritionDayReviewed(LocalDate date)`.
  - `NotificationService.notify(UUID actorId, UUID recipientId, NotificationType type, NotificationPayload payload)` and `NotificationService.notifyGrouped(UUID actorId, UUID recipientId, NotificationType type, NotificationPayload payload, String groupKey)`; both `@Transactional(propagation = MANDATORY)`, return nothing, publish `NotificationCreated(UUID userId, UUID notificationId)` when a row is written. `related_user_id` is always `actorId`.
  - `static String NotificationService.groupKey(NotificationType type, UUID clientId, LocalDate day)` → `"<TYPE>:<clientId>:<yyyy-mm-dd>"`.
  - `NotificationQueries` (JdbcClient): `UUID insert(...)`, `UUID upsertGrouped(...)` (`INSERT … ON CONFLICT (user_id, group_key) DO UPDATE SET payload = EXCLUDED.payload, created_at = EXCLUDED.created_at, read_at = NULL RETURNING id`), `int deleteCreatedBefore(Instant cutoff)`. Task 2 adds the read queries to this class.

- [ ] **Step 1: Write the migration**

`V26__notification.sql`: table `notification` with `id uuid PK DEFAULT gen_random_uuid()`, `user_id` / `related_user_id uuid NOT NULL REFERENCES app_user (id) ON DELETE CASCADE`, `type varchar(32) NOT NULL` + `ck_notification_type` CHECK with the seven values, `payload jsonb NOT NULL`, `channel varchar(16) NOT NULL DEFAULT 'IN_APP'` + `ck_notification_channel CHECK (channel IN ('IN_APP'))`, `group_key varchar(128)`, `created_at timestamptz NOT NULL DEFAULT now()`, `read_at timestamptz`; `CONSTRAINT uq_notification_user_group UNIQUE (user_id, group_key)`; indexes `ix_notification_user_created (user_id, created_at DESC)`, `ix_notification_user_unread (user_id) WHERE read_at IS NULL`, `ix_notification_created (created_at)`, `ix_notification_related (related_user_id)` (the cascade from a deleted client scans it).

- [ ] **Step 2: Write the failing tests** in `NotificationServiceTest extends IntegrationTestBase` (calls inside a `TransactionTemplate`, reads rows with `JdbcClient`; `MutableClock` for time):

```java
@Test void notifyWritesOneUnreadRow()          // coach actor, client recipient, WEEKLY_REVIEW_POSTED: one row, user_id = client, related_user_id = coach, channel IN_APP, read_at null, created_at = clock, payload JSON == {"reviewId":..., "weekStart":"2026-12-14"} (no null keys)
@Test void notifySkipsSelf()                   // actor == recipient: no row, no NotificationCreated event (RecordApplicationEvents)
@Test void groupedRepeatResurfacesSameRow()    // notifyGrouped twice, same key, clock +1h, row marked read between: still one row, same id, read_at null, created_at = second time, payload = second payload
@Test void otherGroupKeyIsAnotherRow()         // same type, different day → two rows
@Test void notifyOutsideTransactionFails()     // IllegalTransactionStateException
@Test void eventPublishedPerWrittenRow()       // RecordApplicationEvents: one NotificationCreated(userId, id) per write, also for a re-surfaced row
@Test void cleanupDeletesOlderThan90Days()     // rows at now-91d and now-89d; NotificationCleanup.run() → only the -89d row stays
@Test void groupKeyFormat()                    // groupKey(RECIPE_CUSTOMIZED, id, 2026-12-22) == "RECIPE_CUSTOMIZED:" + id + ":2026-12-22"
```

In `AccountDeletionTest` add `deletingClientRemovesNotificationsOnBothSides`: a notification coach→client and one client→coach exist; after `DELETE /me` by the client, `notification` has no row with the client in `user_id` or `related_user_id`, and an unrelated coach's row stays.

- [ ] **Step 3: Run them to verify they fail**

Run: `cd backend && ./mvnw test -Dtest='NotificationServiceTest,AccountDeletionTest'`
Expected: compilation failure (types missing).

- [ ] **Step 4: Implement** the files listed. Payload JSON is written with the application's JSON mapper bean (null fields omitted) and bound as `jsonb` (`CAST(:payload AS jsonb)`). `NotificationCleanup.run()` is `@Scheduled(cron = "0 30 3 * * *", zone = "UTC")` and deletes `created_at < clock.instant() - 90 days`.

- [ ] **Step 5: Run the tests, plus the schema guards**

Run: `cd backend && ./mvnw test -Dtest='NotificationServiceTest,AccountDeletionTest,AccountDeletionWipeTest,UserForeignKeyGuardTest,SchemaConstraintsTest'`
Expected: all PASS (the guard needs no allowlist entry).

- [ ] **Step 6: Commit** — `feat(notification): notification table, notify and 90-day cleanup`

---

### Task 2: REST contract and endpoints

**Files:**
- Modify: `docs/api/openapi.yaml` (tag `notifications`, four paths, schemas)
- Create: `backend/src/main/java/com/anafitlab/backend/notification/controller/NotificationController.java`
- Create: `backend/src/main/java/com/anafitlab/backend/notification/dto/NotificationResponse.java`, `NotificationPageResponse.java`, `RelatedUserResponse.java`, `UnreadNotificationCountResponse.java`
- Create: `backend/src/main/java/com/anafitlab/backend/notification/service/NotificationsRead.java`
- Modify: `NotificationQueries.java`, `NotificationService.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/common/security/SecurityConfig.java`
- Modify: `backend/src/main/resources/messages.properties`, `messages_ro.properties`
- Test: `backend/src/test/java/com/anafitlab/backend/notification/NotificationsApiTest.java`

**Interfaces:**
- Consumes: Task 1 table, `NotificationQueries`, `NotificationPayload`.
- Produces:
  - `record NotificationResponse(UUID id, NotificationType type, NotificationPayload payload, RelatedUserResponse relatedUser, Instant createdAt, Instant readAt, boolean available)`; `record RelatedUserResponse(UUID id, String firstName, String lastName)`.
  - `record NotificationPageResponse(List<NotificationResponse> items, int page, int size, long totalItems, int totalPages)`; `record UnreadNotificationCountResponse(long count)`.
  - `NotificationService.list(CurrentUser, int page, int size)`, `unreadCount(CurrentUser)`, `markRead(CurrentUser, UUID id)`, `markAllRead(CurrentUser)`; `markRead` / `markAllRead` publish `NotificationsRead(UUID userId)` when at least one row changed.
  - `NotificationQueries.findForUser(UUID userId, UUID id)` → `Optional<NotificationResponse>` (used by Task 3's listener), `long unreadCount(UUID userId)`.
- Contract schemas (exact names): `AppNotification` (properties as `NotificationResponse`; `type` enum `NotificationType`), `NotificationPayload` (all ten fields optional; `kind` enum `NotificationAssignmentKind: [PLAN, BOOKING]`), `NotificationRelatedUser`, `NotificationPage`, `UnreadNotificationCount`. operationIds: `listNotifications`, `getUnreadNotificationCount`, `markNotificationRead`, `markAllNotificationsRead`. Describe the two live events on `/user/queue/notifications` in the tag description.

`available` rules (one SQL `CASE` in the list query; `link` = a `coach_client` row with `coach_id = user_id`, `client_id = related_user_id`, `status IN ('ACTIVE','PAUSED')`):

| Type | available when |
|---|---|
| `WORKOUT_COMPLETED`, `WORKOUT_SKIPPED` | `link` exists and `workout` with `payload.workoutId` exists |
| `RECIPE_CUSTOMIZED` | `link` exists |
| `WORKOUT_ASSIGNED` BOOKING | `workout` with `payload.workoutId` and `client_id = user_id` exists |
| `WORKOUT_ASSIGNED` PLAN | `workout_plan` with `payload.planId` exists |
| `MEAL_PLAN_ASSIGNED` | `meal_plan` with `payload.planId` exists |
| `WEEKLY_REVIEW_POSTED` | `weekly_review` with `payload.reviewId` exists |
| `NUTRITION_DAY_REVIEWED` | always |

- [ ] **Step 1: Update `openapi.yaml`** with the paths and schemas above (copy the `getUnreadMessageCount` style for 401/403 responses; 404 problem on `markNotificationRead`).

- [ ] **Step 2: Write the failing tests** in `NotificationsApiTest` (MockMvc, rows inserted through `NotificationService` in a `TransactionTemplate`):

```java
@Test void listNewestFirstWithPaging()        // 3 rows at t1<t2<t3, size=2: page 0 = [t3,t2], totalItems 3, totalPages 2; page 1 = [t1]
@Test void listShowsRelatedUserAndPayload()  // relatedUser {id, firstName, lastName} of the coach; payload.weekStart; readAt null
@Test void listOnlyOwnRows()                 // another user's rows never appear
@Test void sizeAbove50Rejected()             // size=51 → 400
@Test void unreadCountCountsOnlyUnread()     // 3 rows, 1 read → {"count":2}
@Test void markReadSetsReadAtOnce()          // POST /{id}/read → 204, readAt set; second call 204 and readAt unchanged
@Test void markReadOthersOrMissingIs404()    // another user's id and a random id → 404, code NOTIFICATION_NOT_FOUND
@Test void markAllRead()                     // 204; unread-count 0; other user's rows untouched
@Test void adminForbiddenAnonymousUnauthorized() // ADMIN 403 on all four; no token 401
@Test void availabilityFollowsRelationship() // coach's WORKOUT_COMPLETED: available true while ACTIVE and PAUSED, false after ENDED; client's WORKOUT_ASSIGNED BOOKING stays true after ENDED
@Test void deletedTargetIsUnavailable()      // booking deleted → its WORKOUT_ASSIGNED false; weekly review deleted → false; NUTRITION_DAY_REVIEWED always true
@Test void readEventsPublishedOnlyOnChange() // RecordApplicationEvents: markRead on unread → one NotificationsRead; on already read → none; markAllRead with nothing unread → none
```

- [ ] **Step 3: Run to verify they fail**

Run: `cd backend && ./mvnw test -Dtest=NotificationsApiTest`
Expected: FAIL (404 on unmapped paths / compile errors).

- [ ] **Step 4: Implement.** Controller on `/notifications` (paging params validated like `WeeklyReviewController`, `@Max(50)`). `SecurityConfig`: `.requestMatchers(API + "/notifications", API + "/notifications/**").hasAnyRole("COACH", "CLIENT")`. Messages: `error.NOTIFICATION_NOT_FOUND=Notification not found.` / `error.NOTIFICATION_NOT_FOUND=Notificarea nu a fost găsită.`

- [ ] **Step 5: Run the tests**

Run: `cd backend && ./mvnw test -Dtest='NotificationsApiTest,NotificationServiceTest'`
Expected: PASS.

- [ ] **Step 6: Commit** — `feat(notification): list, unread count and mark-read endpoints`

---

### Task 3: Live delivery over STOMP

**Files:**
- Create: `backend/src/main/java/com/anafitlab/backend/notification/service/NotificationEvents.java`
- Create: `backend/src/main/java/com/anafitlab/backend/notification/dto/NotificationEventPayload.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/messaging/config/StompAuthInterceptor.java`
- Modify: `docs/api/openapi.yaml` (top-level description: allowed subscriptions)
- Modify: `CLAUDE.md` (chat rule: "a user may subscribe only to their own `/user/queue/chat` and `/user/queue/notifications`")
- Test: `backend/src/test/java/com/anafitlab/backend/notification/NotificationSocketTest.java`; `backend/src/test/java/com/anafitlab/backend/messaging/ChatSocketTest.java` (update `subscribeElsewhereRejected` only if it uses the notifications queue)

**Interfaces:**
- Consumes: `NotificationCreated`, `NotificationsRead` (Tasks 1–2), `NotificationQueries.findForUser`, `unreadCount`.
- Produces: `sealed interface NotificationEventPayload { String type(); }` with `record Created(String type, NotificationResponse notification, long unreadCount)` (type `NOTIFICATION_CREATED`) and `record Read(String type, long unreadCount)` (type `NOTIFICATIONS_READ`); queue constant `"/queue/notifications"`.

- [ ] **Step 1: Write the failing tests** in `NotificationSocketTest` (reuse `ChatSocketTest`'s connect/subscribe helpers; extract them into `support/StompTestClient.java` if copying would duplicate more than a few lines):

```java
@Test void sessionCanSubscribeToBothQueues()       // SUBSCRIBE /user/queue/chat and /user/queue/notifications on one session: both accepted, a chat message still arrives on chat
@Test void createdPushedToRecipientAfterCommit()   // committed notify → recipient gets {type:"NOTIFICATION_CREATED", notification.id, unreadCount:1}; actor's session gets nothing
@Test void resurfacedGroupedRowPushedAgain()       // second notifyGrouped → second NOTIFICATION_CREATED with the same notification.id
@Test void rolledBackNotifyPushesNothing()         // notify then setRollbackOnly → no frame within the wait
@Test void readPushedToAllOwnSessions()            // two sessions of the same user; markRead via REST → both get {type:"NOTIFICATIONS_READ", unreadCount:0}
@Test void subscribeToOtherQueueStillRejected()    // /user/queue/other → ERROR frame and close
```

- [ ] **Step 2: Run to verify they fail**

Run: `cd backend && ./mvnw test -Dtest=NotificationSocketTest`
Expected: FAIL (subscription refused / no frames).

- [ ] **Step 3: Implement.** `NotificationEvents` mirrors `ChatEvents` (`@TransactionalEventListener(AFTER_COMMIT)`, `convertAndSendToUser(userId, "/queue/notifications", payload)`, catch-and-log `RuntimeException`); for `Created` it loads the row via `findForUser` (skip if gone). `StompAuthInterceptor` accepts the two destinations (constant `NOTIFICATIONS_DESTINATION = "/user/queue/notifications"`), update its javadoc.

- [ ] **Step 4: Run the socket tests**

Run: `cd backend && ./mvnw test -Dtest='NotificationSocketTest,ChatSocketTest,StompSessionExpiryTest'`
Expected: PASS.

- [ ] **Step 5: Commit** — `feat(notification): push notification events over STOMP`

---

### Task 4: Workout triggers

**Files:**
- Modify: `backend/src/main/java/com/anafitlab/backend/workout/service/WorkoutExecutionService.java` (`finish`, `skip`)
- Modify: `backend/src/main/java/com/anafitlab/backend/workout/service/ClientPlanService.java` (`assign`)
- Modify: `backend/src/main/java/com/anafitlab/backend/workout/service/ScheduledWorkoutService.java` (`book`)
- Test: `backend/src/test/java/com/anafitlab/backend/workout/ClientWorkoutLifecycleTest.java`, `ClientPlanAssignTest.java`, `ScheduledWorkoutTest.java`
- Create (test helper): `backend/src/test/java/com/anafitlab/backend/support/NotificationRows.java` — `List<Map<String,Object>> forUser(UUID userId)` returning `type`, `related_user_id`, `payload` (as parsed map), `read_at`, newest first. Tasks 4 and 5 use it.

**Interfaces:**
- Consumes: `NotificationService.notify`, `NotificationPayload` factories (Task 1).
- Calls (exact): `finish` → `notify(client.id(), workout.getCoachId(), WORKOUT_COMPLETED, workoutCompleted(workout.getId(), workout.getName(), request == null ? null : request.rating()))`; `skip` → `notify(client.id(), workout.getCoachId(), WORKOUT_SKIPPED, workoutSkipped(workout.getId(), workout.getName()))`; `ClientPlanService.assign` → one `notify(coach.id(), request.clientId(), WORKOUT_ASSIGNED, workoutPlanAssigned(plan.getId(), plan.getName(), plan.getStartDate()))` after the copies; `book` → `notify(coach.id(), request.clientId(), WORKOUT_ASSIGNED, workoutBooked(saved.getId(), saved.getName(), saved.getScheduledDate()))`.

- [ ] **Step 1: Write the failing tests** (one per existing file, using its setup):

```java
// ClientWorkoutLifecycleTest
@Test void finishNotifiesCoach()           // coach has one WORKOUT_COMPLETED, related = client, payload {workoutId, workoutName, stars:4}; client has none
@Test void finishWithoutRatingOmitsStars() // payload has no "stars" key
@Test void skipNotifiesCoach()             // one WORKOUT_SKIPPED, payload {workoutId, workoutName}
@Test void finishWithoutSetsWritesNothing()// 409 NO_SETS_LOGGED → coach has no rows
@Test void rateWritesNothing()             // rate after finish without rating → still exactly one row
// ClientPlanAssignTest
@Test void assignNotifiesClientOnce()      // plan with several workouts → client has exactly one WORKOUT_ASSIGNED, payload {kind:"PLAN", planId, planName, startDate}
// ScheduledWorkoutTest
@Test void bookNotifiesClient()            // one WORKOUT_ASSIGNED, payload {kind:"BOOKING", workoutId, workoutName, date}
@Test void editingOrDeletingBookingWritesNothing() // update + delete → still exactly one row
```

- [ ] **Step 2: Run to verify they fail**

Run: `cd backend && ./mvnw test -Dtest='ClientWorkoutLifecycleTest,ClientPlanAssignTest,ScheduledWorkoutTest'`
Expected: the new tests FAIL (no rows).

- [ ] **Step 3: Implement** the four calls.

- [ ] **Step 4: Run the workout tests**

Run: `cd backend && ./mvnw test -Dtest='ClientWorkout*Test,ClientPlan*Test,ScheduledWorkoutTest,CoachSeesResultsTest'`
Expected: PASS.

- [ ] **Step 5: Commit** — `feat(notification): notify on workout completion, skip, plan assignment and booking`

---

### Task 5: Nutrition and review triggers

**Files:**
- Modify: `backend/src/main/java/com/anafitlab/backend/nutrition/service/ClientMealItemService.java` (`patchIngredient`, `addIngredient`, `deleteIngredient`)
- Modify: `backend/src/main/java/com/anafitlab/backend/nutrition/service/ClientMealPlanService.java` (`assign`)
- Modify: `backend/src/main/java/com/anafitlab/backend/review/service/WeeklyReviewService.java` (`create`)
- Modify: `backend/src/main/java/com/anafitlab/backend/review/service/NutritionDayReviewService.java` (inside `upsert`, i.e. inside each `writes.execute`)
- Test: `backend/src/test/java/com/anafitlab/backend/nutrition/ClientMealIngredientEditsTest.java`, `ClientMealPlansTest.java`; `backend/src/test/java/com/anafitlab/backend/review/WeeklyReviewsTest.java`, `NutritionDayReviewsTest.java`

**Interfaces:**
- Consumes: `notify`, `notifyGrouped`, `groupKey`, `NotificationPayload` factories (Task 1); `NotificationRows` (Task 4).
- Calls (exact): the three ingredient methods, only when `caller.role() == Role.CLIENT`, after the change → `notifyGrouped(caller.id(), plan.getCoachId(), RECIPE_CUSTOMIZED, recipeCustomized(date), groupKey(RECIPE_CUSTOMIZED, clientId, date))` where `plan` is the item's meal plan and `date` the meal's day already computed in the method; `ClientMealPlanService.assign` → `notify(coach.id(), clientId, MEAL_PLAN_ASSIGNED, mealPlanAssigned(saved.getId(), saved.getName(), saved.getStartDate()))`; `WeeklyReviewService.create` → `notify(current.id(), clientId, WEEKLY_REVIEW_POSTED, weeklyReviewPosted(saved.getId(), saved.getWeekStart()))`; `NutritionDayReviewService.upsert` → `notifyGrouped(coachId, clientId, NUTRITION_DAY_REVIEWED, nutritionDayReviewed(day), groupKey(NUTRITION_DAY_REVIEWED, clientId, day))`.

- [ ] **Step 1: Write the failing tests:**

```java
// ClientMealIngredientEditsTest
@Test void clientEditsNotifyCoachOncePerDay()   // client patches grams, adds and removes an ingredient on one meal day → coach has one RECIPE_CUSTOMIZED, payload {date}, unread
@Test void editAfterReadResurfaces()            // mark it read, edit again same day → same row id, read_at null
@Test void otherDayIsAnotherNotification()      // edit on a second day → two rows
@Test void coachEditsWriteNothing()             // coach patches an ingredient → no rows for anyone
@Test void rejectedEditWritesNothing()          // client deletes a planned ingredient → 409 MEAL_ITEM_PLANNED, no rows
// ClientMealPlansTest
@Test void assignNotifiesClient()               // one MEAL_PLAN_ASSIGNED {planId, planName, startDate}
// WeeklyReviewsTest
@Test void createNotifiesClient()               // one WEEKLY_REVIEW_POSTED {reviewId, weekStart}, related = coach
@Test void updateWritesNothing()                // PUT → still one row
@Test void duplicateWeeklyReviewWritesNothingNew() // 409 WEEKLY_REVIEW_EXISTS → still one row
// NutritionDayReviewsTest
@Test void daySetNotifiesClient()               // one NUTRITION_DAY_REVIEWED {date}
@Test void daySetTwiceGivesOneUnreadRow()       // PUT, mark read, PUT again → one row, read_at null
@Test void dayDeleteWritesNothing()             // DELETE → row unchanged
```

- [ ] **Step 2: Run to verify they fail**

Run: `cd backend && ./mvnw test -Dtest='ClientMealIngredientEditsTest,ClientMealPlansTest,WeeklyReviewsTest,NutritionDayReviewsTest'`
Expected: new tests FAIL.

- [ ] **Step 3: Implement** the calls.

- [ ] **Step 4: Run the full backend suite**

Run: `cd backend && ./mvnw test`
Expected: 0 failures, 0 errors.

- [ ] **Step 5: Commit** — `feat(notification): notify on recipe customization, meal plan assignment and reviews`

---

### Task 6: App data layer and live session

**Files:**
- Regenerate: `app/lib/core/api/generated/` (command in Global Constraints)
- Create: `app/lib/features/notifications/notifications_repository.dart`
- Create: `app/lib/features/notifications/notification_session.dart`
- Modify: `app/lib/features/messages/chat_socket.dart` (second subscription and stream)
- Modify: `app/test/support/fake_chat_socket.dart`, `app/test/support/fake_api.dart` (if it fakes the API per operation)
- Modify: `app/lib/features/coach/shell/coach_shell.dart`, `app/lib/features/client/client_shell.dart` (`ref.watch(notificationSessionProvider)` next to `chatSessionProvider`)
- Test: `app/test/features/notifications/parse_notification_event_test.dart`, `notification_session_test.dart`, `notification_list_test.dart`

**Interfaces:**
- Consumes: generated `AppNotification`, `NotificationPage`, operations from Task 2.
- Produces:
  - In `chat_socket.dart`: `sealed class NotificationEvent`; `final class NotificationCreatedEvent(AppNotification notification, int unreadCount)`; `final class NotificationsReadEvent(int unreadCount)`; `NotificationEvent? parseNotificationEvent(String? body)` (null for unknown type or bad JSON); `ChatSocket.notificationEvents` → `Stream<NotificationEvent>`; `StompChatSocket.notificationsDestination = '/user/queue/notifications'`, subscribed on every (re)connect next to `destination`. `FakeChatSocket.emitNotification(NotificationEvent)`.
  - `NotificationsRepository(Api)`: `Future<NotificationPage> page(int page, {int size = 20})`, `Future<int> unreadCount()`, `Future<void> markRead(String id)`, `Future<void> markAllRead()`; `notificationsRepositoryProvider`.
  - `unreadNotificationCountProvider`: `AsyncNotifierProvider<UnreadNotificationCount, int>`, rebuilt per signed-in user id (like `unreadMessageCountProvider`), with `void set(int count)`.
  - `notificationListProvider`: `AsyncNotifierProvider.autoDispose<NotificationList, NotificationListState>`; `NotificationListState(List<AppNotification> items, bool hasMore)`; methods `loadMore()`, `onLive(AppNotification n)` (removes any item with the same id, inserts at index 0), `markRead(String id)` (API, then sets `readAt` locally), `markAllRead()`.
  - `notificationSessionProvider`: `Provider<NotificationSession>`; the session listens to `socket.notificationEvents` (Created → `unread.set(count)` and, if the list provider is alive, `onLive`; Read → `unread.set(count)`) and to `socket.connection` (on a transition to connected after a non-connected state: invalidate `unreadNotificationCountProvider` and `notificationListProvider`). The socket connection itself stays owned by `ChatSession`.

- [ ] **Step 1: Regenerate the client** and check it compiles: `cd app && dart run swagger_parser && dart run build_runner build -d && flutter analyze lib/core/api`
Expected: no errors; `AppNotification` and `NotificationPayload` exist.

- [ ] **Step 2: Write the failing tests:**

```dart
// parse_notification_event_test.dart
test('NOTIFICATION_CREATED parses notification and count');
test('NOTIFICATIONS_READ parses count');
test('unknown type and bad JSON give null');
// notification_session_test.dart (FakeChatSocket + fake API)
test('created event sets unread count');
test('read event sets unread count');
test('reconnect re-reads unread count');           // fake API count changes from 1 to 4; connected→disconnected→connected → provider value 4
test('created event for loaded id moves row to top'); // list loaded [a, b]; Created(b') → [b', a], length 2  (createdEventForLoadedIdMovesRowToTop)
test('sign-out resets the count');                 // provider rebuilt for no user → 0, no API call
// notification_list_test.dart
test('loads first page and loadMore appends');     // 25 items: first 20, hasMore true; after loadMore 25, hasMore false
test('markRead sets readAt locally');
test('markAllRead marks every loaded item');
```

- [ ] **Step 3: Run to verify they fail**

Run: `cd app && flutter test test/features/notifications`
Expected: FAIL (missing files).

- [ ] **Step 4: Implement** the files listed.

- [ ] **Step 5: Run the tests, including chat**

Run: `cd app && flutter test test/features/notifications test/features/messages`
Expected: all pass.

- [ ] **Step 6: Commit** — `feat(app): notifications data layer and live session`

---

### Task 7: Bell, notifications page and routing

**Files:**
- Create: `app/lib/features/notifications/notification_bell.dart`
- Create: `app/lib/features/notifications/notifications_page.dart`
- Create: `app/lib/features/notifications/notification_text.dart` (text + relative time)
- Create: `app/lib/features/notifications/notification_target.dart`
- Modify: `app/lib/core/routing/router.dart` (routes, `_known`, `_signedInOnly`, redirect, `Routes.mealsOn`)
- Modify: `app/lib/features/coach/shell/coach_shell.dart`, `app/lib/features/client/client_shell.dart`
- Modify: `app/lib/core/l10n/app_en.arb`, `app_ro.arb` (then `flutter gen-l10n` as the project does)
- Test: `app/test/features/notifications/notification_target_test.dart`, `notification_text_test.dart`, `notification_bell_test.dart`, `notifications_page_test.dart`; `app/test/core/routing/` redirect test file (add cases)

**Interfaces:**
- Consumes: Task 6 providers; existing `Routes.coachBooking(id, clientId:)`, `Routes.coachClientMeals(clientId, date:)`, `Routes.workout(id)`, `Routes.workouts`, `Routes.reviews`, `Routes.meals`.
- Produces:
  - `Routes.notifications = '/notifications'` (client only: coach redirected to `Routes.coachNotifications`, admin to `Routes.home`), `Routes.coachNotifications = '/coach/notifications'`, `static String mealsOn(DateTime date) => '$meals?date=${isoDate(date)}'`.
  - `String? notificationTarget(AppNotification n)` — null when `!n.available`:

    | Type | Target |
    |---|---|
    | WORKOUT_COMPLETED / SKIPPED | `Routes.coachBooking(payload.workoutId, clientId: relatedUser.id)` |
    | RECIPE_CUSTOMIZED | `Routes.coachClientMeals(relatedUser.id, date: payload.date)` |
    | WORKOUT_ASSIGNED BOOKING | `Routes.workout(payload.workoutId)` |
    | WORKOUT_ASSIGNED PLAN | `Routes.workouts` |
    | MEAL_PLAN_ASSIGNED | `Routes.mealsOn(payload.startDate)` |
    | WEEKLY_REVIEW_POSTED | `Routes.reviews` |
    | NUTRITION_DAY_REVIEWED | `Routes.mealsOn(payload.date)` |

  - `String notificationText(AppLocalizations l, Locale locale, AppNotification n)`; `String relativeTimeLabel(AppLocalizations l, Locale locale, DateTime moment, {required DateTime now})`: under 1 min "Just now", under 60 min "N min ago", under 24 h "N h ago", the previous local day "Yesterday", otherwise `dayLabel` from `chat_format.dart`.
  - `NotificationBell` (`ConsumerWidget`): `IconButton` with `Icons.notifications_outlined`, tooltip `notificationsOpen`; when count > 0 a `Badge` like the coach menu badge ("99+" above 99, accent colours), wrapped in `Semantics(label: notificationsUnreadBadge(count), excludeSemantics: true)`; `onPressed` goes to the role's page. Key `ValueKey('notification-bell')`.
- Placement: coach wide sidebar — a `Row(AppLogo, Spacer, NotificationBell)` replacing the logo-only header; coach narrow `AppBar.actions: [NotificationBell()]`; client wide `NavigationRail.leading: NotificationBell()`; client narrow `AppBar.actions: [NotificationBell(), signOut, SizedBox(width: 4)]`.
- Page: title `notificationsTitle`; header action `TextButton(notificationsMarkAllRead)` disabled when no unread loaded; `ListView` rows (`ListTile`: leading icon per type — `check_circle_outline`, `cancel_outlined`, `restaurant_menu`, `fitness_center`, `restaurant`, `rate_review_outlined`, `fact_check_outlined`; title = text, bold when unread; subtitle = relative time, plus `notificationUnavailable` when `!available`; trailing 8 px accent dot when unread); "Load more" `TextButton(notificationsLoadMore)` when `hasMore`; empty state `notificationsEmpty`; loading and error states as other list pages. Tap: `markRead(id)` (if unread) then `context.go(target)`; if target null show `SnackBar(notificationUnavailable)`.

Strings (key: en / ro), `{name}` = "firstName lastName", dates formatted like `dayLabel`:

| Key | en | ro |
|---|---|---|
| notificationsTitle | Notifications | Notificări |
| notificationsOpen | Notifications | Notificări |
| notificationsUnreadBadge(count) | {count} unread notifications | {count} notificări necitite |
| notificationsMarkAllRead | Mark all as read | Marchează toate ca citite |
| notificationsLoadMore | Load more | Încarcă mai multe |
| notificationsEmpty | No notifications yet | Nicio notificare deocamdată |
| notificationUnavailable | This item is no longer available | Acest element nu mai este disponibil |
| notificationWorkoutCompleted(name, workout) | {name} completed {workout} | {name} a finalizat {workout} |
| notificationWorkoutCompletedStars(name, workout, stars) | {name} completed {workout} · {stars}★ | {name} a finalizat {workout} · {stars}★ |
| notificationWorkoutSkipped(name, workout) | {name} skipped {workout} | {name} a omis {workout} |
| notificationRecipeCustomized(name, date) | {name} changed a recipe in their meals for {date} | {name} a modificat o rețetă din mesele din {date} |
| notificationWorkoutBooked(name, workout, date) | {name} scheduled {workout} for {date} | {name} a programat {workout} pe {date} |
| notificationWorkoutPlanAssigned(name, plan, date) | {name} assigned you the plan {plan}, starting {date} | {name} ți-a atribuit planul {plan}, din {date} |
| notificationMealPlanAssigned(name, plan, date) | {name} assigned you the meal plan {plan}, starting {date} | {name} ți-a atribuit planul alimentar {plan}, din {date} |
| notificationWeeklyReviewPosted(name, date) | {name} wrote your review for the week of {date} | {name} ți-a scris review-ul pentru săptămâna din {date} |
| notificationNutritionDayReviewed(name, date) | {name} gave feedback on your meals for {date} | {name} ți-a dat feedback pe mesele din {date} |
| timeJustNow | Just now | Acum |
| timeMinutesAgo(count) | {count} min ago | acum {count} min |
| timeHoursAgo(count) | {count} h ago | acum {count} h |
| timeYesterday | Yesterday | Ieri |

(Reuse an existing "Yesterday" key if `chat_format.dart` already has one instead of adding `timeYesterday`.)

- [ ] **Step 1: Write the failing tests:**

```dart
// notification_target_test.dart: one test per row of the target table, plus 'unavailable gives null'
// notification_text_test.dart: each type in en; COMPLETED with and without stars; one ro case; relativeTimeLabel boundaries (59 s, 59 min, 23 h, yesterday, older)
// notification_bell_test.dart: hidden badge at 0; shows 3; shows 99+ at 120; Semantics label "3 unread notifications"; tap goes to /coach/notifications for a coach and /notifications for a client
// notifications_page_test.dart: lists rows newest first; unread row bold with dot; Load more appends; empty state; Mark all as read clears dots and badge; tapping an available row marks it read and navigates; tapping an unavailable row shows the snackbar and stays
// router redirect tests: /notifications for client stays, coach → /coach/notifications, admin → /home; /coach/notifications for client → /home; signed-out → login with from
```

- [ ] **Step 2: Run to verify they fail**

Run: `cd app && flutter test test/features/notifications test/core/routing`
Expected: FAIL.

- [ ] **Step 3: Implement** the files and the shell placement.

- [ ] **Step 4: Run the full app suite and analyzer**

Run: `cd app && flutter analyze && flutter test`
Expected: no analyzer issues; all tests pass (existing shell tests updated only where the header layout changed).

- [ ] **Step 5: Commit** — `feat(app): notification bell, page and routing`

---

### Task 8: Docs

**Files:**
- Modify: `docs/domain-model.md` (Romanian, like the rest): replace the §8 `notification` table with the spec's data model; add decision #58 (the spec's ten decisions plus the four planning deviations above, condensed like #56/#57); in §11 item 8, mark "notificări în aplicație (decizia #58): făcut"; in decision rows #40, #44, #51, #54, #55 leave the history as is.
- Modify: `docs/superpowers/specs/2026-12-22-notifications-design.md` (status line: implemented on `feature/notifications`; a "Planning deviations" section listing the four deviations).

- [ ] **Step 1: Edit both documents.**
- [ ] **Step 2: Check consistency:** `grep -n "sent_at\|notification" docs/domain-model.md` shows no leftover `sent_at` in the `notification` table and #58 present.
- [ ] **Step 3: Commit** — `docs: notifications in domain model and spec`
