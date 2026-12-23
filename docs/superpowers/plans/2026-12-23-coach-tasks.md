# Coach Tasks Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A coach gives a client one-off to-dos with an optional due day; the client ticks them off; both are notified in-app.

**Architecture:** A new backend feature package `task` (JPA entity `Task`, Spring Data repository, `TaskService`, controller) following the weekly-review pattern: `ClientAccessPolicy` for coach access, `ClientToday` for overdue and the due-day check, `AuthorLookup` for the coach's name, `NotificationService` (#58) for the two new notification types. The Flutter app gets a `features/tasks/` folder: repository and providers, a `TasksCard` shown on the coach's client profile page and on the client's Home, a tasks page for each side, and a task dialog.

**Tech Stack:** Spring Boot 4.1.1 / Java 21, PostgreSQL + Flyway, Testcontainers + MockMvc; Flutter, Riverpod, go_router, generated retrofit client (swagger_parser), arb l10n.

**Spec:** `docs/superpowers/specs/2026-12-22-coach-tasks-design.md`

## Global Constraints

- Statuses (exact): `OPEN`, `DONE`, `CANCELLED`. Tick `OPEN → DONE` sets `completed_at`; undo `DONE → OPEN` clears it; both idempotent; a `CANCELLED` task is never ticked or undone (409 `TASK_NOT_OPEN`).
- `due_date` is a `date` (no timezone, #37); overdue = `OPEN` and `due_date` before `ClientToday.of(clientId)`; computed, never stored.
- Coach create / edit / cancel: current coach with an `ACTIVE` relationship (`ClientAccessPolicy.requireWriteAccess` + role COACH); edit and cancel only the coach's own `OPEN` tasks; any access failure is 404 (`CLIENT_NOT_FOUND`, or `TASK_NOT_FOUND` for a missing task, another client's task or another coach's task).
- Read: `ClientAccessPolicy.requireReadAccess` (coach `ACTIVE`/`PAUSED`, client own id); every task of the client is visible, from any coach.
- Client tick / undo: allowed only when the client's current relationship is `ACTIVE` with the task's `coach_id`; otherwise 404 `TASK_NOT_FOUND` (project rule: answer 404 when access fails, as `DiaryEatenService`).
- Validation: title trimmed 1–200 (`REQUIRED`, `TOO_LONG`); description trimmed, empty = null, ≤ 2000 (`TOO_LONG`); a due day set or changed must not be before the client's today (`DUE_DATE_IN_PAST`, field `dueDate`); ≤ 50 `OPEN` tasks per client (409 `TOO_MANY_OPEN_TASKS`, checked under a lock on the coach–client row).
- Lists: open list (`GET …/tasks`) → all open, ordered `due_date` ascending nulls last, then `created_at` descending, then `id`;  history (`GET …/tasks/history`) → `DONE` and `CANCELLED`, ordered `coalesce(completed_at, updated_at)` descending, then `id`; `size` default 20, max 50.
- Notifications: `TASK_ASSIGNED` to the client on create, payload `{taskId, title, dueDate?}`; `TASK_COMPLETED` to the coach on a real `OPEN → DONE`, `notifyGrouped` with key `NotificationService.groupKey(TASK_COMPLETED, clientId, clientToday)`, payload `{taskId, title}`. Edit, cancel, undo and a repeated tick notify nobody.
- Endpoints: COACH and CLIENT only (ADMIN 403 via `SecurityConfig`, anonymous 401).
- Contract first in `docs/api/openapi.yaml`; regenerate the app client (`cd app && dart run swagger_parser && dart run build_runner build -d`); never hand-edit `app/lib/core/api/generated/` or `app_localizations*.dart`.
- Schema only via Flyway: `V27__task.sql`. Every FK to `app_user` `ON DELETE CASCADE`.
- UI strings in `app_en.arb` and `app_ro.arb`; current time via `core/time.dart`.
- Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Plan clarifications of the spec (ruled here)

1. A client tick/undo without permission answers 404 `TASK_NOT_FOUND` (the spec says "read-only" without a code; 404 follows the project's access rule and #51).
2. The coach's "Tasks entry on the client profile page" is a `TasksCard` with a "See all" link, the same way Reviews, Progress and Meals are reached (cards on `client_profile_page.dart`). The same card (client variant) is the client's Home card.
3. The spec's `?state=OPEN|CLOSED` query parameter becomes two paths, `GET …/tasks` (open) and `GET …/tasks/history` (closed, paged), so each operation has one response type in the contract and the generated client; same data and order.

## Review Focus

1. Overdue and the due-day check must use the client's timezone, not the server's: a client in UTC−10 at 23:00 on the 22nd may set a due day of the 22nd. Pinned in Task 1 (`dueDateUsesClientToday`).
2. Two coaches' tasks for one client: after a coach change the client keeps seeing the former coach's open tasks but cannot tick them, and the new coach sees but cannot edit them. Pinned in Task 2 (`formerCoachTaskIsReadOnlyForBoth`).
3. Concurrent creates around the 50-open limit must not exceed it. Pinned in Task 1 (`concurrentCreatesRespectLimit`, using `support/RowLockRace`).
4. Ticking twice (double tap) writes one notification and keeps the first `completed_at`. Pinned in Task 2 (`tickTwiceKeepsFirstCompletedAt`).
5. The Home card's Undo after the task moved away must restore it in the card. Pinned in Task 4 (`undoFromSnackbarRestoresTask`).

---

### Task 1: Task table, contract, coach endpoints and lists

**Files:**
- Create: `backend/src/main/resources/db/migration/V27__task.sql`
- Create: `backend/src/main/java/com/anafitlab/backend/task/entity/Task.java`, `task/entity/TaskStatus.java`
- Create: `backend/src/main/java/com/anafitlab/backend/task/repository/TaskRepository.java`
- Create: `backend/src/main/java/com/anafitlab/backend/task/dto/TaskRequest.java`, `TaskResponse.java`, `TaskPageResponse.java`
- Create: `backend/src/main/java/com/anafitlab/backend/task/service/TaskService.java`
- Create: `backend/src/main/java/com/anafitlab/backend/task/controller/TaskController.java`
- Modify: `docs/api/openapi.yaml` (tag `tasks`; all seven operations from the spec now, including the two client ones Task 2 implements)
- Modify: `backend/src/main/java/com/anafitlab/backend/common/security/SecurityConfig.java`, `messages.properties`, `messages_ro.properties`
- Test: `backend/src/test/java/com/anafitlab/backend/task/CoachTasksTest.java`

**Interfaces:**
- Produces:
  - Migration `V27__task.sql`: table `task` per the spec's data model with constraints `ck_task_status`, `ck_task_title CHECK (char_length(title) BETWEEN 1 AND 200)`, `ck_task_description CHECK (description IS NULL OR char_length(description) BETWEEN 1 AND 2000)`, `ck_task_completed CHECK ((status = 'DONE') = (completed_at IS NOT NULL))`; indexes `ix_task_client_status_due (client_id, status, due_date)`, `ix_task_coach (coach_id)`. The same migration replaces `ck_notification_type` with the seven existing values plus `TASK_ASSIGNED`, `TASK_COMPLETED` (Task 2 uses them).
  - `enum TaskStatus { OPEN, DONE, CANCELLED }`.
  - `record TaskRequest(String title, String description, LocalDate dueDate)`.
  - `record TaskResponse(UUID id, String title, String description, LocalDate dueDate, TaskStatus status, boolean overdue, Instant completedAt, Instant createdAt, AuthorResponse coach, boolean editable)` (`AuthorResponse` from `profile.dto`, as weekly reviews).
  - `record TaskPageResponse(List<TaskResponse> items, int page, int size, long totalItems, int totalPages)`.
  - `TaskService`: `List<TaskResponse> listOpen(CurrentUser, UUID clientId)`, `TaskPageResponse listClosed(CurrentUser, UUID clientId, int page, int size)`, `TaskResponse create(CurrentUser, UUID clientId, TaskRequest)`, `TaskResponse update(CurrentUser, UUID clientId, UUID id, TaskRequest)`, `TaskResponse cancel(CurrentUser, UUID clientId, UUID id)`; package-private helper `TaskResponse respond(CurrentUser caller, Task task, LocalDate clientToday)` computing `overdue` and `editable` (Task 2 extends `editable` for clients).
  - Paths: `GET /clients/{clientId}/tasks` → JSON array of `Task` (open list, operationId `listOpenTasks`); `GET /clients/{clientId}/tasks/history?page=&size=` → `TaskPage` (operationId `listTaskHistory`); `POST …/tasks` (`createTask`), `PUT …/tasks/{id}` (`updateTask`), `POST …/tasks/{id}/cancel` (`cancelTask`), `PUT …/tasks/{id}/done` (`completeTask`), `DELETE …/tasks/{id}/done` (`reopenTask`). OpenAPI schemas: `Task`, `TaskPage`, `TaskRequest`, `TaskStatus`.
  - SecurityConfig: `.requestMatchers(API + "/clients/*/tasks", API + "/clients/*/tasks/**").hasAnyRole("COACH", "CLIENT")`.
  - Messages: `error.TASK_NOT_FOUND`, `error.TASK_NOT_OPEN`, `error.TOO_MANY_OPEN_TASKS`, field message `DUE_DATE_IN_PAST` (en/ro, follow existing keys' style).



- [ ] **Step 1: Update `openapi.yaml`** with the tag, schemas and the seven operations (401/403/404/409 responses in the style of the weekly-review paths).

- [ ] **Step 2: Write the failing tests** in `CoachTasksTest extends IntegrationTestBase` (MockMvc, `TestFixtures`, `MutableClock` at `2026-12-23T12:00:00Z`, client timezone `Europe/Bucharest` unless stated):

```java
@Test void coachCreatesTask()                  // 201; body title trimmed, description null for "  ", dueDate, status OPEN, overdue false, coach {id,firstName,lastName}, editable true; row exists
@Test void validationErrors()                  // title "" → 400 REQUIRED; 201 chars → TOO_LONG; description 2001 → TOO_LONG; dueDate yesterday (client's) → DUE_DATE_IN_PAST
@Test void dueDateUsesClientToday()            // clock 2026-12-23T08:30:00Z, client tz Pacific/Honolulu (still 22 Dec): dueDate 2026-12-22 accepted; Bucharest client: 2026-12-22 rejected
@Test void fiftyFirstOpenTaskRejected()        // 50 OPEN exist → 409 TOO_MANY_OPEN_TASKS; DONE/CANCELLED don't count
@Test void concurrentCreatesRespectLimit()     // 49 OPEN; two creates race (RowLockRace) → one 201, one 409; 50 OPEN rows
@Test void pausedEndedOtherCoachOtherClient()  // create/update/cancel: PAUSED → 404, ENDED → 404, unrelated coach → 404 CLIENT_NOT_FOUND; task id of another client → 404 TASK_NOT_FOUND
@Test void updateOnlyOwnOpen()                 // update own OPEN → 200 with new values; DONE or CANCELLED → 409 TASK_NOT_OPEN; another coach's task (new coach after change) → 404 TASK_NOT_FOUND
@Test void updateKeepsPastDueDateIfUnchanged() // task due 2026-12-20 (inserted directly) edited with same dueDate → 200; changed to 2026-12-21 → DUE_DATE_IN_PAST
@Test void cancelOpenOnly()                    // cancel OPEN → status CANCELLED; again → 409 TASK_NOT_OPEN
@Test void openListOrder()                     // due 12-30, due 12-25, no due (older), no due (newer) → [12-25, 12-30, newer, older]; DONE/CANCELLED excluded
@Test void historyOrderAndPaging()             // DONE at t3, CANCELLED updated t2, DONE t1, size=2 → page0 [t3,t2], totalItems 3, totalPages 2
@Test void overdueAroundClientMidnight()       // due 2026-12-22, OPEN: overdue true in Bucharest at 12:00Z; false for a Honolulu client at 08:30Z
@Test void pausedCoachReadsEditableFalse()     // PAUSED: GET 200, editable false
@Test void clientReadsOwnListOnly()            // client GET own → 200; another client's id → 404
@Test void adminForbidden()                    // ADMIN → 403 on GET and POST
```

- [ ] **Step 3: Run to verify they fail**

Run: `cd backend && ./mvnw test -Dtest=CoachTasksTest`
Expected: FAIL (compilation / 404 on unmapped paths).

- [ ] **Step 4: Implement.** `create` locks the coach–client row with `CoachClientRepository.findCurrentByCoachIdAndClientIdForUpdate` (filter `ACTIVE`, else 404 `CLIENT_NOT_FOUND`) before counting OPEN tasks. Use `TrimmedText` for title and description. Timestamps via `@CreationTimestamp` / `@UpdateTimestamp` as `WeeklyReview`.

- [ ] **Step 5: Run the tests, plus the schema guards**

Run: `cd backend && ./mvnw test -Dtest='CoachTasksTest,UserForeignKeyGuardTest,AccountDeletionWipeTest,SchemaConstraintsTest,NotificationServiceTest'`
Expected: PASS.

- [ ] **Step 6: Commit** — `feat(task): task table, contract and coach endpoints`

---

### Task 2: Client tick / undo and notifications

**Files:**
- Modify: `TaskService.java`, `TaskController.java`
- Modify: `backend/src/main/java/com/anafitlab/backend/notification/dto/NotificationType.java` (two values), `NotificationPayload.java` (fields `taskId`, `title`, `dueDate`; factories), `notification/repository/NotificationQueries.java` (`available` CASE)
- Modify: `docs/api/openapi.yaml` (`NotificationType` enum + `NotificationPayload` fields)
- Test: `backend/src/test/java/com/anafitlab/backend/task/ClientTasksTest.java`, `backend/src/test/java/com/anafitlab/backend/notification/NotificationsApiTest.java` (availability cases)

**Interfaces:**
- Consumes: Task 1's service, `respond`, V27 CHECK; `NotificationService.notify / notifyGrouped / groupKey`; `support/NotificationRows`.
- Produces:
  - `TaskService.complete(CurrentUser client, UUID clientId, UUID id)` and `reopen(...)` → `TaskResponse`.
  - `NotificationType.TASK_ASSIGNED`, `TASK_COMPLETED`; `NotificationPayload.taskAssigned(UUID taskId, String title, LocalDate dueDate)`, `taskCompleted(UUID taskId, String title)` (record gains `taskId`, `title`, `dueDate` as the last three components; existing factories pass null).
  - `available`: `TASK_ASSIGNED` → `EXISTS task t WHERE t.id = payload.taskId`; `TASK_COMPLETED` → `link.current AND EXISTS task`.
  - `editable` for a client: status `OPEN` or `DONE`, and the client's current relationship (`findCurrentByClientId`) is `ACTIVE` with `coach_id = task.coach_id`.
- Calls: `create` → `notify(coach.id(), clientId, TASK_ASSIGNED, taskAssigned(saved.getId(), saved.getTitle(), saved.getDueDate()))`; `complete` on a real `OPEN → DONE` → `notifyGrouped(client.id(), task.getCoachId(), TASK_COMPLETED, taskCompleted(id, title), groupKey(TASK_COMPLETED, clientId, clientToday.of(clientId)))`.

- [ ] **Step 1: Update `openapi.yaml`** (`NotificationType` enum, `NotificationPayload` optional `taskId`, `title`, `dueDate`).

- [ ] **Step 2: Write the failing tests** in `ClientTasksTest` (and two cases in `NotificationsApiTest`):

```java
@Test void clientTicksAndUndoes()              // PUT done → 200 status DONE, completedAt = clock; DELETE done → OPEN, completedAt null
@Test void tickTwiceKeepsFirstCompletedAt()    // tick, clock +1h, tick → 200, completedAt unchanged; coach has exactly one TASK_COMPLETED row
@Test void undoOpenIsNoOp()                    // DELETE done on OPEN → 200 OPEN
@Test void cancelledCannotBeTickedOrUndone()   // PUT/DELETE done on CANCELLED → 409 TASK_NOT_OPEN
@Test void pausedClientCannotTick()            // PAUSED → 404 TASK_NOT_FOUND; GET shows editable false
@Test void formerCoachTaskIsReadOnlyForBoth()  // coach A task; relationship ENDED; coach B ACTIVE: client GET sees A's task (coach A's name), editable false, tick → 404; coach B GET sees it, editable false, update → 404 TASK_NOT_FOUND
@Test void coachCannotTick()                   // coach PUT done → 404 TASK_NOT_FOUND
@Test void otherClientsTaskIs404()             // client ticks another client's task via own clientId path → 404
@Test void createNotifiesClient()              // client has one TASK_ASSIGNED, related = coach, payload {taskId, title, dueDate}; without dueDate the key is absent
@Test void ticksGroupedPerClientDay()          // tick task1, mark read, tick task2 same client day → one row, unread, payload = task2; next client day → second row
@Test void editCancelUndoNotifyNobody()        // after create: update, cancel another, tick+undo a third → coach has only the TASK_COMPLETED from the tick, client only the TASK_ASSIGNED rows
// NotificationsApiTest
@Test void taskAssignedUnavailableWhenTaskGone()   // task row deleted directly → available false
@Test void taskCompletedFollowsRelationship()      // coach's TASK_COMPLETED: true while ACTIVE/PAUSED, false after ENDED
```

- [ ] **Step 3: Run to verify they fail**

Run: `cd backend && ./mvnw test -Dtest='ClientTasksTest,NotificationsApiTest'`
Expected: new tests FAIL.

- [ ] **Step 4: Implement.** Lock the task row (`@Lock(PESSIMISTIC_WRITE)` finder) in `complete` / `reopen` so a double tick is serialised.

- [ ] **Step 5: Run the full backend suite**

Run: `cd backend && ./mvnw test`
Expected: 0 failures, 0 errors.

- [ ] **Step 6: Commit** — `feat(task): client tick and undo, task notifications`

---

### Task 3: App data layer and task notifications

**Files:**
- Regenerate: `app/lib/core/api/generated/`
- Create: `app/lib/features/tasks/tasks_repository.dart`
- Modify: `app/lib/features/notifications/notification_target.dart`, `notification_text.dart`
- Modify: `app/lib/core/routing/router.dart` (route constants only: `Routes.tasks = '/tasks'`, `static String coachClientTasks(String clientId) => '${coachClient(clientId)}/tasks'`; the pages come in Task 4)
- Modify: `app/lib/core/l10n/app_en.arb`, `app_ro.arb` (the two notification strings)
- Test: `app/test/features/tasks/tasks_repository_test.dart`; `app/test/features/notifications/notification_target_test.dart`, `notification_text_test.dart` (new cases)

**Interfaces:**
- Consumes: generated `Task`, `TaskPage`, `TaskRequest`, operations from Tasks 1–2.
- Produces:
  - `TasksRepository(Api)`: `Future<List<Task>> open(String clientId)`, `Future<TaskPage> history(String clientId, int page, {int size = 20})`, `Future<Task> create(String clientId, TaskRequest)`, `Future<Task> update(String clientId, String id, TaskRequest)`, `Future<Task> cancel(String clientId, String id)`, `Future<Task> complete(String clientId, String id)`, `Future<Task> reopen(String clientId, String id)`; `tasksRepositoryProvider`.
  - `openTasksProvider`: `FutureProvider.autoDispose.family<List<Task>, String>` (clientId).
  - `taskHistoryProvider`: `AsyncNotifierProvider.autoDispose.family<TaskHistory, TaskHistoryState, String>`; `TaskHistoryState(List<Task> items, bool hasMore)`; `loadMore()`.
  - `TaskActions` (plain class via `taskActionsProvider`): `create`, `update`, `cancel`, `complete`, `reopen`, each calling the repository then invalidating `openTasksProvider(clientId)` and `taskHistoryProvider(clientId)`.
  - Notification targets: `TASK_ASSIGNED` → `Routes.tasks`; `TASK_COMPLETED` → `Routes.coachClientTasks(relatedUser.id)`.
  - Strings: `notificationTaskAssigned(name, title)` en "{name} gave you a task: {title}" / ro "{name} ți-a dat o sarcină: {title}"; `notificationTaskCompleted(name, title)` en "{name} completed {title}" / ro "{name} a finalizat {title}". Icons in `notifications_page.dart`: `TASK_ASSIGNED` `Icons.checklist`, `TASK_COMPLETED` `Icons.task_alt`.

- [ ] **Step 1: Regenerate the client** and run `flutter analyze lib/core/api` (no errors; `Task`, `TaskPage`, the two new `NotificationType` values exist).
- [ ] **Step 2: Write the failing tests:** repository calls hit the right fake-API operations and `TaskActions` invalidates both providers (`complete invalidates open and history`); history `loadMore` appends and sets `hasMore` false on the last page; target and text cases for both new types (en and one ro).
- [ ] **Step 3: Run to verify they fail:** `cd app && flutter test test/features/tasks test/features/notifications` — FAIL.
- [ ] **Step 4: Implement** the files listed.
- [ ] **Step 5: Run:** `cd app && flutter analyze && flutter test test/features/tasks test/features/notifications` — pass.
- [ ] **Step 6: Commit** — `feat(app): tasks data layer and task notifications`

---

### Task 4: Task pages, card and dialog

**Files:**
- Create: `app/lib/features/tasks/tasks_card.dart`, `tasks_page.dart`, `task_dialog.dart`, `task_widgets.dart` (shared row: title, description, due label, overdue badge, status label)
- Modify: `app/lib/core/routing/router.dart` (GoRoutes: client `/tasks` in the client shell, coach `tasks` under `${Routes.coachClients}/:clientId`; `_known`, `_signedInOnly`, `_coachClientPath` regex gains `/tasks`, client-only redirect for `/tasks` like `/reviews`)
- Modify: `app/lib/features/client_profile/client_profile_page.dart` (coach variant: `TasksCard` after `WeeklyReviewsCard`), `app/lib/features/client/home/client_home_page.dart` (client variant after `WeeklyReviewsCard`)
- Modify: `app_en.arb`, `app_ro.arb`
- Test: `app/test/features/tasks/tasks_card_test.dart`, `tasks_page_test.dart`, `task_dialog_test.dart`; router redirect test cases

**Interfaces:**
- Consumes: Task 3 providers, `TaskActions`, routes.
- Produces: `TasksCard({required String clientId, required bool isCoach})`; `TasksPage({required String clientId, required bool isCoach})`; `Future<void> showTaskDialog(BuildContext, {required String clientId, Task? task, required DateTime clientToday})`.

Behaviour (spec "App" section, exact):
- **Card**: title "Tasks"; up to 5 open tasks; coach variant shows rows without checkboxes and an "Add task" button when the coach can write (same `canWrite` signal the profile page passes to `WeeklyReviewsCard`); client variant shows a checkbox per row (enabled when `editable`) and is hidden when nothing is open; footer "See all (N)" → the page. Ticking on the card: call `complete`, the row leaves, a `SnackBar("Marked as done", action: Undo)` whose action calls `reopen`.
- **Page**: sections "Open" and "History"; history with "Load more"; coach: tapping an own `editable` task opens the dialog in edit mode; client: checkboxes in Open (and an undo tick on `DONE` history rows) enabled by `editable`; when any visible task is not `editable` for the client, a note "You can tick tasks while your coach relationship is active." under the Open header. `PAUSED` coach sees the existing paused banner pattern of `WeeklyReviewsPage`.
- **Row**: title; description as a second line (max 2 lines); due label "Due {date}" (date via `dayLabel`-style formatting from `chat_format.dart`); overdue: error-colour "Overdue" label; history label "Done on {date}" or "Cancelled"; former coach's name ("From {coach}") when the task's coach is not the current viewer (coach view) or not the client's current coach (client view).
- **Dialog**: fields Title (required, max 200, counter), Description (optional, max 2000), Due day (optional; date picker `firstDate` = client today; a clear button); Save; in edit mode an extra "Cancel task" text button asking "Cancel this task? The client will see it as cancelled." with Confirm / Keep. Server field errors map onto the fields via the existing error helpers.

Strings (key: en / ro):

| Key | en | ro |
|---|---|---|
| tasksTitle | Tasks | Sarcini |
| tasksOpen | Open | Deschise |
| tasksHistory | History | Istoric |
| tasksAdd | Add task | Adaugă o sarcină |
| tasksSeeAll(count) | See all ({count}) | Vezi toate ({count}) |
| tasksEmptyOpen | No open tasks | Nicio sarcină deschisă |
| tasksEmptyHistory | Nothing here yet | Nimic deocamdată |
| tasksLoadMore | Load more | Încarcă mai multe |
| taskDue(date) | Due {date} | Termen {date} |
| taskOverdue | Overdue | Întârziată |
| taskDoneOn(date) | Done on {date} | Finalizată pe {date} |
| taskCancelled | Cancelled | Anulată |
| taskFromCoach(name) | From {name} | De la {name} |
| taskMarkedDone | Marked as done | Marcată ca finalizată |
| taskUndo | Undo | Anulează |
| taskReadOnlyNote | You can tick tasks while your coach relationship is active. | Poți bifa sarcinile cât timp relația cu coach-ul este activă. |
| taskDialogNewTitle | New task | Sarcină nouă |
| taskDialogEditTitle | Edit task | Editează sarcina |
| taskFieldTitle | Title | Titlu |
| taskFieldDescription | Description (optional) | Descriere (opțional) |
| taskFieldDue | Due day (optional) | Termen (opțional) |
| taskSave | Save | Salvează |
| taskCancelAction | Cancel task | Anulează sarcina |
| taskCancelConfirm | Cancel this task? The client will see it as cancelled. | Anulezi sarcina? Clientul o va vedea ca anulată. |
| taskCancelConfirmYes | Cancel task | Anulează sarcina |
| taskCancelConfirmNo | Keep | Păstrează |
| errorTOO_MANY_OPEN_TASKS (via existing error_messages mapping) | This client already has 50 open tasks. | Clientul are deja 50 de sarcini deschise. |
| errorTASK_NOT_OPEN | This task is no longer open. | Sarcina nu mai este deschisă. |
| fieldDUE_DATE_IN_PAST | The due day can't be in the past. | Termenul nu poate fi în trecut. |

(Reuse existing keys for Save / Load more if equivalent ones exist; follow `core/errors/error_messages.dart` for how error codes map to strings.)

- [ ] **Step 1: Write the failing tests:**

```dart
// tasks_card_test.dart
testWidgets('client card hidden when nothing is open');
testWidgets('client card shows at most 5 and See all (N)');
testWidgets('ticking removes the row and shows Marked as done');
testWidgets('undo from snackbar restores task');           // undoFromSnackbarRestoresTask
testWidgets('coach card shows Add task only when the coach can write');
// tasks_page_test.dart
testWidgets('open then history, Load more appends');
testWidgets('overdue row shows Overdue in the error colour');
testWidgets('client checkboxes disabled and note shown when not editable');
testWidgets('coach taps own editable task opens edit dialog; others do nothing');
testWidgets('former coach name shown');
// task_dialog_test.dart
testWidgets('title required and max 200');
testWidgets('server DUE_DATE_IN_PAST shown on the due field');
testWidgets('cancel task asks for confirmation and calls cancel');
// router tests: /tasks client stays, coach → dashboard, signed out → login; /coach/clients/x/tasks coach ok, client → /home
```

- [ ] **Step 2: Run to verify they fail:** `cd app && flutter test test/features/tasks test/core/routing` — FAIL.
- [ ] **Step 3: Implement** the files and placements.
- [ ] **Step 4: Run the full app suite and analyzer:** `cd app && flutter analyze && flutter test` — no issues, all pass.
- [ ] **Step 5: Commit** — `feat(app): task pages, card and dialog`

---

### Task 5: Docs

**Files:**
- Modify: `docs/domain-model.md` (Romanian): replace the §8 `task` table with the spec's data model; add decision #59 (the spec's ten decisions, the three plan clarifications above, condensed like #58); add `TASK_ASSIGNED` and `TASK_COMPLETED` to the `notification` type list in §8 and to #58's type list only as a note "(+2 din #59)"; §11 item 8: mark `task` done (decision #59), keep `calendar_event`, `appointment`, `reschedule_request` pending; §8.2 rule for future slices: `task` is now an existing table covered by the cascade.
- Modify: `docs/superpowers/specs/2026-12-22-coach-tasks-design.md` (status: implemented on `feature/coach-tasks`; a "Planning deviations" section with the three clarifications).

- [ ] **Step 1: Edit both documents.**
- [ ] **Step 2: Check:** `grep -n "due_at" docs/domain-model.md` shows no hit in the `task` table; `#59` present.
- [ ] **Step 3: Commit** — `docs: coach tasks in domain model and spec`
