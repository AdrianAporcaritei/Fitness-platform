# Coach tasks — design

Status: implemented on `feature/coach-tasks`. Recorded as domain model decision #59 and the `task` entity update (§8). Where this text and "Planning deviations" differ, the latter is what was built.

## Goal

A coach gives a client one-off to-dos ("send your measurements by Friday", "book a blood test") with an optional due day; the client ticks them off; the coach sees what is open, overdue and done. Both sides are told through in-app notifications (#58).

## Scope

In: the `task` table; coach create / edit / cancel; client tick / undo; open list and paged history for both sides; computed overdue; two notification types; a coach sub-page under the client, a client page and a Home card.

Out: recurring tasks and habits (a separate later slice, if ever); client-created tasks; notes or attachments on ticking; reminders before the due day; tasks in the calendar; delete; audit log; tasks on the coach dashboard.

## Decisions (become domain model decision #59)

1. **One-off to-dos only.** No repeat rule, no per-day check-ins.
2. **The client only ticks and undoes.** Tick: `OPEN → DONE` (sets `completed_at`); undo: `DONE → OPEN` (clears it); both idempotent. The coach alone creates, edits and cancels.
3. **Optional due day** `due_date date` (planned value without timezone, #37), replacing `due_at timestamptz`. Overdue is computed: `OPEN` and `due_date` before the client's today (`ClientToday`).
4. **Coach access** as weekly reviews (#54) via `ClientAccessPolicy`: create / edit / cancel need the current coach with an `ACTIVE` relationship; `PAUSED` is read-only (#31); `ENDED` gives no access; any access failure is 404. A new coach sees former coaches' tasks read-only (#34) and edits only their own.
5. **Edit** (title, description, due day) only for `OPEN` tasks. **Cancel** `OPEN → CANCELLED` is final. **No delete:** a mistaken task is cancelled.
6. **Client access:** the client sees all their own tasks from every coach, with the coach's name, also after `ENDED` and without a coach. Tick and undo need an `ACTIVE` relationship with that task's coach (as #40, #51); otherwise read-only. A cancelled task cannot be ticked.
7. **Validation:** title trimmed, 1–200 characters (`REQUIRED`, `TOO_LONG`); description trimmed, empty = null, at most 2000 (`TOO_LONG`); a due day set or changed cannot be before the client's today (`DUE_DATE_IN_PAST`); at most 50 `OPEN` tasks per client (409 `TOO_MANY_OPEN_TASKS`).
8. **Notifications (#58):** `TASK_ASSIGNED` to the client on create, payload `{taskId, title, dueDate?}`; `TASK_COMPLETED` to the coach on tick, grouped one per (coach, client, client's today) with group key `TASK_COMPLETED:<clientId>:<yyyy-mm-dd>`, payload `{taskId, title}` of the latest tick. Edit, cancel and undo notify nobody.
9. **Account deletion (§8.2):** `client_id` and `coach_id` are `ON DELETE CASCADE`; `UserForeignKeyGuardTest` covers the table.
10. **No audit log** (#42 covers health and profile data, not coaching content).

## Data model

`task` (replaces the §8 entity):

| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| client_id | uuid FK → app_user, ON DELETE CASCADE, not null | |
| coach_id | uuid FK → app_user, ON DELETE CASCADE, not null | the author |
| title | varchar(200) not null | CHECK 1–200 characters |
| description | text null | CHECK null or 1–2000 characters |
| due_date | date null | |
| status | varchar not null + CHECK (`OPEN`, `DONE`, `CANCELLED`) | |
| completed_at | timestamptz null | set only while `DONE` |
| created_at, updated_at | timestamptz not null | |

Index (`client_id`, `status`, `due_date`); index (`coach_id`) for the cascade.

The `notification` type CHECK gains `TASK_ASSIGNED` and `TASK_COMPLETED` (new migration). `NotificationPayload` gains `taskId`, `title`, `dueDate`.

## API

Defined in `docs/api/openapi.yaml` before implementation. Paths under `/clients/{clientId}/tasks`, callable by COACH and CLIENT (a client only with their own id); ADMIN 403.

| Endpoint | Who | Behaviour |
|---|---|---|
| `GET …/tasks?state=OPEN` | both | all open tasks (≤ 50): with a due day first, earliest due first; then without, newest first |
| `GET …/tasks?state=CLOSED&page=&size=` | both | done and cancelled, newest first (`completed_at`, else `updated_at`); `size` default 20, max 50 |
| `POST …/tasks` | coach | 201; body `{title, description?, dueDate?}` |
| `PUT …/tasks/{id}` | coach | replace title, description, due day; `OPEN` only |
| `POST …/tasks/{id}/cancel` | coach | `OPEN → CANCELLED` |
| `PUT …/tasks/{id}/done` | client | tick; idempotent |
| `DELETE …/tasks/{id}/done` | client | undo; idempotent |

Task response: `id`, `title`, `description`, `dueDate`, `status`, `overdue`, `completedAt`, `createdAt`, `coach {id, firstName, lastName}`, `editable` (for the calling coach: own `OPEN` task with an `ACTIVE` relationship; for the client: may tick / undo now).

Errors: 404 `CLIENT_NOT_FOUND`, `TASK_NOT_FOUND` (also another client's task); 400 field errors `REQUIRED`, `TOO_LONG`, `DUE_DATE_IN_PAST`; 409 `TASK_NOT_OPEN` (edit or cancel a task that is not open, tick a cancelled one), 409 `TOO_MANY_OPEN_TASKS`.

Notification `available`: `TASK_ASSIGNED` while the task exists; `TASK_COMPLETED` while the coach has a current (`ACTIVE` / `PAUSED`) relationship and the task exists. Tap targets: `TASK_ASSIGNED` → client `/tasks`; `TASK_COMPLETED` → `/coach/clients/:id/tasks`. Texts: "{name} gave you a task: {title}" / "{name} ți-a dat o sarcină: {title}"; "{name} completed {title}" / "{name} a finalizat {title}".

## App

- **Coach `/coach/clients/:id/tasks`**, linked from the client profile page next to Progress, Reviews, Meals. Open section (status icon, title, description line, "Due Fri 26 Dec", overdue in the error colour with "Overdue"); History section (done / cancelled with "Done on …" / "Cancelled", former coach's name, "Load more"). "Add task" opens a dialog (title, optional description, optional due day via a date picker starting at the client's today); tapping an own open task while `ACTIVE` opens the same dialog to edit, with "Cancel task" behind a confirmation. `PAUSED`: read-only with the existing paused banner.
- **Client Home card "Tasks"**: up to 5 open tasks with checkboxes and "See all (N)"; hidden when nothing is open. Ticking moves the task away and shows a snackbar "Marked as done" with Undo.
- **Client `/tasks`**: open tasks with checkboxes, then History (done tasks with an undoable tick while allowed; cancelled shown "Cancelled by {coach}"). Without permission the checkboxes are disabled with a short explanation.
- Buttons and checkboxes follow `editable`; the app does not re-derive the rules. All strings in English and Romanian.

## Testing

Backend (Testcontainers): create / edit / cancel as the `ACTIVE` coach; the same with `PAUSED`, `ENDED`, another coach, another client → 404 or 409 as specified; a new coach sees but cannot edit a former coach's task; validation (blank and 201-character title, 2001-character description, due day before the client's today in their timezone via `MutableClock`, the 51st open task); tick and undo incl. repeats and rejections (`PAUSED`, former coach's task, cancelled task); order and paging of `OPEN` and `CLOSED`; `overdue` around the client's midnight; `editable` per caller; ADMIN 403; notifications (`TASK_ASSIGNED` on create, `TASK_COMPLETED` grouped per client per day, none on edit / cancel / undo, `available` after the coach change); the wipe and guard tests cover the table.

App (flutter_test): dialog validation; overdue label; tick with Undo; Home card hidden when empty and the "See all" count; read-only states; routes and redirects; the two notification texts and tap targets.

## Docs

`docs/domain-model.md`: the `task` entity above, decision #59, the §11 item 8 note. This spec.

## Planning deviations

1. A client tick or undo without permission answers 404 `TASK_NOT_FOUND` (the text above says "read-only" without a code; 404 follows the project's access rule and #51).
2. The coach's Tasks entry on the client profile page is a `TasksCard` with a "See all" link, the way Reviews, Progress and Meals are reached. The same card (client variant) is the client's Home card.
3. The `?state=OPEN|CLOSED` query parameter became two paths, `GET …/tasks` (open) and `GET …/tasks/history` (closed, paged), so each operation has one response type in the contract and the generated client; same data and order.
4. Added after the final review: when a relationship becomes `ENDED` (coach or client ends it), that coach's `OPEN` tasks for the client become `CANCELLED` in the same transaction (`updated_at` set, `completed_at` null), with no notification. `DONE` tasks stay `DONE`; `PAUSED` cancels nothing. A former coach's tasks therefore never stay open or count toward the 50-task limit.
