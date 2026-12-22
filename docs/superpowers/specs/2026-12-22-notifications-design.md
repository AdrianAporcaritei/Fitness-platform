# In-app notifications — design

Status: implemented on `feature/notifications` (approved in conversation 2026-12-22). Becomes domain model decision #58 and the `notification` entity update (§8).

## Goal

Coaches and clients see in the app what the other side did that concerns them: a bell with an unread count, a list, and a tap that opens the right screen. It delivers the notifications earlier slices postponed to slice 8 (`RECIPE_CUSTOMIZED` in CLAUDE.md, and the "no notifications" lines of decisions #40, #44, #54 and #55).

## Scope

In: a `notification` table, notifications written by existing coach and client actions, REST endpoints to list them and mark them read, live delivery over the existing STOMP connection, deletion after 90 days, a bell and a notifications page for the coach and for the client.

Out: email and push channels (the `channel` column stays for them); notification preferences; chat messages (chat has its own live unread badge); a client accepting an invite; notifications for editing, moving or deleting bookings, plans and reviews, and for stars added later; a delete action; ADMIN notifications; appointments, tasks and reminders (later parts of slice 8).

## Decisions (become domain model decision #58)

1. **In-app only.** `channel` is kept but its CHECK allows only `IN_APP`.
2. **Seven types:**

   | Type | Written by | Recipient |
   |---|---|---|
   | `WORKOUT_COMPLETED` | `WorkoutExecutionService.finish` | the workout's coach |
   | `WORKOUT_SKIPPED` | `WorkoutExecutionService.skip` | the workout's coach |
   | `RECIPE_CUSTOMIZED` | `ClientMealItemService` add / patch / delete ingredient, only when the caller is the client | the meal plan's coach |
   | `WORKOUT_ASSIGNED` | `ClientPlanService.assign` (`kind = PLAN`), `ScheduledWorkoutService.book` (`kind = BOOKING`) | the client |
   | `MEAL_PLAN_ASSIGNED` | `ClientMealPlanService.assign` | the client |
   | `WEEKLY_REVIEW_POSTED` | `WeeklyReviewService.create` | the client |
   | `NUTRITION_DAY_REVIEWED` | `NutritionDayReviewService.set` | the client |

   One plan assignment is one notification, not one per workout in the plan.
3. **Same transaction.** Each trigger calls `NotificationService.notify(...)` inside its own transaction: if the action rolls back, so does the notification. Live delivery happens after commit.
4. **Grouping:** `RECIPE_CUSTOMIZED` is one per (coach, client, day of the edited meal); `NUTRITION_DAY_REVIEWED` is one per (client, day reviewed). A repeat updates the existing row (`payload`, `created_at = now`, `read_at = null`) through `INSERT … ON CONFLICT (user_id, group_key) DO UPDATE`, so it comes back to the top as unread. All other types are one row per action.
5. **Never about your own action.** `notify` skips a recipient equal to the actor; the coach editing a client's meals writes nothing.
6. **Text is not stored.** The app builds it from `type` + `payload` in the current language; names come live from `related_user_id`.
7. **Kept 90 days**, read or not, then deleted by a daily job. No delete endpoint.
8. **Stale targets.** If what a notification points to was deleted, or the coach no longer has access (coach change, `ENDED`), opening it hits the existing 404; the notification row then shows "This item is no longer available". The new coach sees no notifications from before their relationship.
9. **Account deletion (§8.2):** `user_id` and `related_user_id` are both `ON DELETE CASCADE`, so a deleted client's notifications and the coach's notifications about them disappear. `UserForeignKeyGuardTest` covers the table.
10. **Live delivery** uses `/user/queue/notifications` on the existing socket. The subscription rule becomes "only your own `/user/queue/chat` or `/user/queue/notifications`"; the socket stays receive-only (#56).

## Data model

`notification` (replaces the §8 entity):

| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK → app_user, ON DELETE CASCADE, not null | recipient |
| related_user_id | uuid FK → app_user, ON DELETE CASCADE, not null | the other party: the client for a coach, the coach for a client |
| type | varchar not null + CHECK | the seven type values above |
| payload | jsonb not null | see below |
| channel | varchar not null default `IN_APP` + CHECK (`IN_APP`) | |
| group_key | varchar null | e.g. `RECIPE_CUSTOMIZED:<clientId>:2026-12-22`; unique (`user_id`, `group_key`) |
| created_at | timestamptz not null | |
| read_at | timestamptz null | |

`sent_at` is dropped from the entity until an email or push channel exists.

Indexes: (`user_id`, `created_at desc`); partial on (`user_id`) where `read_at is null`; (`created_at`) for the cleanup.

Payload per type (written through one small record per type, read as one flat object):

| Type | Payload |
|---|---|
| `WORKOUT_COMPLETED` | `workoutId`, `workoutName`, `stars` (null if not given) |
| `WORKOUT_SKIPPED` | `workoutId`, `workoutName` |
| `RECIPE_CUSTOMIZED` | `date` (the meal's day) |
| `WORKOUT_ASSIGNED` | `kind` (`PLAN` / `BOOKING`); PLAN: `planId`, `planName`, `startDate`; BOOKING: `workoutId`, `workoutName`, `date` |
| `MEAL_PLAN_ASSIGNED` | `planId`, `planName`, `startDate` |
| `WEEKLY_REVIEW_POSTED` | `reviewId`, `weekStart` |
| `NUTRITION_DAY_REVIEWED` | `date` |

## API

Defined in `docs/api/openapi.yaml` before implementation. COACH and CLIENT only: ADMIN gets 403, unauthenticated 401.

- `GET /notifications?page=&size=`: newest first; `size` default 20, max 50 (same paging style as weekly reviews). Item: `id`, `type`, `payload` (`NotificationPayload`, all fields optional: `kind`, `workoutId`, `workoutName`, `stars`, `planId`, `planName`, `startDate`, `date`, `weekStart`, `reviewId`), `relatedUser {id, firstName, lastName}`, `createdAt`, `readAt`.
- `GET /notifications/unread-count`: `{count}`.
- `POST /notifications/{id}/read`: 204, idempotent; another user's or a missing id is 404 `NOTIFICATION_NOT_FOUND`.
- `POST /notifications/read-all`: 204.

Live events on `/user/queue/notifications`, sent after commit to the recipient only:

- `NOTIFICATION_CREATED {notification, unreadCount}`: a new row or a re-surfaced grouped row.
- `NOTIFICATIONS_READ {unreadCount}`: after `read` or `read-all`, so the user's other sessions update.

A failed live send is logged and ignored; the app re-reads `unread-count` on reconnect.

Cleanup: a daily `@Scheduled` job deletes rows with `created_at` older than 90 days.

## App

- **Bell** with unread badge (accent colour, "99+", Semantics label "N unread notifications"): in the `AppBar` actions on narrow layouts, at the top of the coach sidebar / client rail on wide ones. The coach's menu-button messages badge is unchanged.
- **Page** `/coach/notifications` and `/client/notifications`: newest first, "Load more" (20 at a time), a row per notification (type icon, localised text with the other person's name, relative time, unread dot and stronger text), "Mark all as read" in the header, empty state "No notifications yet".
- **Tap** marks the row read and opens its target:

  | Type | Target |
  |---|---|
  | `WORKOUT_COMPLETED` / `WORKOUT_SKIPPED` | coach's view of that client's workout result |
  | `RECIPE_CUSTOMIZED` | coach's view of that client's meals on `date` |
  | `WORKOUT_ASSIGNED` BOOKING | client's workout screen |
  | `WORKOUT_ASSIGNED` PLAN | client's Upcoming workouts |
  | `MEAL_PLAN_ASSIGNED` | client's meals on `startDate` |
  | `WEEKLY_REVIEW_POSTED` | client's reviews list |
  | `NUTRITION_DAY_REVIEWED` | client's meals on `date` |

  Exact routes are fixed in the plan. If the target fails to load with 404, the row shows "This item is no longer available".
- **`NotificationSession`** provider, next to `ChatSession` on the same socket: holds the unread count, inserts or moves rows to the top on `NOTIFICATION_CREATED`, updates the count on `NOTIFICATIONS_READ`, re-reads `unread-count` on reconnect, clears on sign-out.
- All strings in English and Romanian.

## Planning deviations

Where these differ from the sections above, these apply.

1. **Client page route is `/notifications`**, not `/client/notifications`: client routes in this app have no prefix. The coach page is `/coach/notifications`.
2. **"No longer available" is computed by the server** as `available: boolean` on every list item, instead of the app noticing a failed target load (decision 8). Coach rows are unavailable without a current `ACTIVE`/`PAUSED` relationship, and workout rows also when the workout was deleted; client rows only when the target was deleted; `NUTRITION_DAY_REVIEWED` is always available. An unavailable row shows "This item is no longer available" and tapping it only marks it read.
3. **One flat record `NotificationPayload` with one static factory per type**, instead of one record per type. The JSON and the contract stay the flat object above.
4. **The OpenAPI schema is named `AppNotification`**, so the generated Dart class does not clash with Flutter's `Notification`.

## Implementation notes

1. A re-surfaced grouped notification also updates `related_user_id` to the new actor (so a new coach re-reviewing a day the former coach reviewed is named).
2. After `read` / `read-all` the app re-reads the unread count over REST too, so the badge is right without the socket.
3. Only ingredient edits by the client notify (`RECIPE_CUSTOMIZED`); item-level edits (servings, adding or removing a whole item) do not.

## Testing

Backend (Testcontainers):

- Each trigger, through its real endpoint: the right recipient gets exactly one notification with the expected `type`, `payload` and `related_user_id`; the actor gets none.
- No notification for: the coach editing the client's meals, editing a weekly review, `rate`.
- Grouping: two ingredient edits for the same meal day give one row, unread again with a newer `created_at`; another day gives a second row; the same for two day-feedback PUTs.
- Rollback: a trigger action that fails validation leaves no notification.
- Endpoints: paging and order, `unread-count`, `read` (own; another user's and missing → 404; twice), `read-all`, ADMIN 403, unauthenticated 401.
- Live: `NOTIFICATION_CREATED` reaches the recipient's queue; `NOTIFICATIONS_READ` reaches the user's other session; subscribing to another user's notification queue is refused.
- Cleanup: rows older than 90 days go, newer stay.
- Account deletion: the existing wipe test and `UserForeignKeyGuardTest` cover the table; plus a direct check that the coach's notifications about the deleted client are gone.

App (flutter_test): bell badge (hidden at 0, count, 99+); page (list, load more, empty, mark all read); tap marks read and routes correctly for each type; the "no longer available" row; the session's handling of each live event and of reconnect.

## Docs

`docs/domain-model.md`: the `notification` entity above, decision #58, the §11 item 8 note. CLAUDE.md: the chat rule's subscription wording.
