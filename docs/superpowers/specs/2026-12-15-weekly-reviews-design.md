# Coach weekly reviews: design

Date: 2026-12-15. Status: approved in brainstorming, awaiting written-spec review.

## Goal

The coach gives each client periodic feedback: one review per calendar week, with 1–5 stars and a message. The client sees it. This is coach → client feedback. The client's own workout rating (decision #13, `feedback`) is unchanged.

## Decisions (from brainstorming)

| Topic | Choice |
|---|---|
| What the feedback attaches to | A calendar week (Monday–Sunday, by the client's date), not a workout and not a single running rating |
| Rating | One overall 1–5 rating plus a message; no per-area ratings |
| Visibility | The client sees their reviews |
| After posting | The author edits or deletes while the relationship is `ACTIVE`; no client reply (that belongs to chat) |
| Placement | A card on the coach's client page and on the client's Home, plus a full list page; nothing on the coach dashboard |
| Storage | New table `weekly_review` keyed by client, coach and week (approach 1) |

## Rules

**Who can write**
- Only the client's current coach with an `ACTIVE` relationship creates, edits or deletes, and only their own reviews (`coach_id` = them).
- `PAUSED`: the coach reads only (#31). `ENDED`: that coach has no access.
- A new coach sees the earlier coaches' reviews read-only (#34: the new coach sees the full history).
- The client never writes. ADMIN never reads or writes.
- Every access failure is 404, as elsewhere. This covers a client calling a write, a coach editing someone else's review, a `PAUSED` / `ENDED` relationship and an unknown id. Client-level failures use `CLIENT_NOT_FOUND` through `ClientAccessPolicy` (`requireReadAccess` for GET, `requireWriteAccess` plus a COACH role check for writes). A review that is missing, belongs to another client, or isn't the caller's own is `WEEKLY_REVIEW_NOT_FOUND`.

**Which weeks**
- `week_start` must be a Monday (400 `WEEK_NOT_MONDAY`).
- The week must have started in the client's time zone (`ClientToday`): `week_start <= currentWeekStart`. A later week gives 400 `WEEK_IN_FUTURE`.
- The week must overlap the relationship: `week_start + 6 >= started_at` converted to a date in the client's time zone. Otherwise 400 `WEEK_BEFORE_RELATIONSHIP`. Only `ACTIVE` relationships write, so there's no end bound.
- One review per `(client, coach, week)`. A second create gives 409 `WEEKLY_REVIEW_EXISTS`, and the error carries the existing review's `id`.
- The week of an existing review cannot be changed.

**Content**
- `rating`: required, 1–5.
- `message`: required, trimmed, 1–2000 characters after trimming.

**Client side**
- The client sees all their own reviews from any coach, each labelled with the coach's name, read-only. That holds while `PAUSED`, after `ENDED`, and without a coach.

**Other**
- Account deletion: a client's reviews are deleted with the account (`ON DELETE CASCADE` on `client_id`, listed in §8.2).
- Not audited (#42 covers health and profile data, not coaching content).
- Domain model: decision #13 unchanged. New decision #54 and a new `weekly_review` entity in §8.

## API (contract-first, `docs/api/openapi.yaml`, tag `reviews`)

**`GET /clients/{clientId}/weekly-reviews?page=0&size=20`** (size 1–100)
- 200 `WeeklyReviewPage`: `{ items: WeeklyReview[], page, size, totalItems, totalPages, currentWeekStart, firstWeekStart }`, the same paged shape as `ClientWorkoutPage` (`totalItems` / `totalPages`).
- Items are sorted by `weekStart` descending, then `createdAt` descending.
- `currentWeekStart` (date) is the Monday of the client's current week in their time zone. The app uses it for the week picker and the default week without knowing the zone.
- `firstWeekStart` (date, nullable) is the Monday of the week the current relationship started, in the client's time zone; null when the client has no current relationship. The week picker offers only weeks within the relationship, and the app has no other way to know `started_at`.

**`WeeklyReview`**
- Fields: `id`, `weekStart` (date), `rating`, `message`, `coach` (the existing `Author` schema: `id`, `firstName`, `lastName`, `role`; the backend reuses `AuthorLookup`), `createdAt`, `updatedAt`, `canEdit`.
- `canEdit` is true only when the caller is the author and the relationship is `ACTIVE`.

**`POST /clients/{clientId}/weekly-reviews`**
- Body `CreateWeeklyReviewRequest { weekStart, rating, message }`. Returns 201 `WeeklyReview`.
- Errors: 400 validation / `WEEK_NOT_MONDAY` / `WEEK_IN_FUTURE` / `WEEK_BEFORE_RELATIONSHIP`, 404, 409 `WEEKLY_REVIEW_EXISTS` (with `existingId`).
- `existingId` is an optional property on the shared `Problem` schema, present for `WEEKLY_REVIEW_EXISTS`. Backend: `WeeklyReviewExistsException extends ApiException`, and `GlobalExceptionHandler` sets the property (like `RateLimitedException` sets `Retry-After`). App: `ApiError.existingId`.
- `message` is validated after trimming (1–2000 characters after trimming); the request schema keeps `minLength: 1` / `maxLength: 2000`.

**`PUT /clients/{clientId}/weekly-reviews/{id}`**
- Body `UpdateWeeklyReviewRequest { rating, message }`. Returns 200 `WeeklyReview`. Errors: 400, 404.

**`DELETE /clients/{clientId}/weekly-reviews/{id}`**
- Returns 204. Errors: 404.

The cards use `GET` with `size=1`; there is no separate "latest" endpoint.

## Backend

**Package `review/`:** `controller/`, `service/`, `repository/`, `entity/`, `dto/`.

**Migration `V23__weekly_review.sql`**
- `id uuid PK`.
- `client_id uuid NOT NULL REFERENCES app_user ON DELETE CASCADE`.
- `coach_id uuid NOT NULL REFERENCES app_user ON DELETE CASCADE`, like every other `coach_id` column (coach account deletion does not exist yet).
- `week_start date NOT NULL CHECK (extract(isodow from week_start) = 1)`.
- `rating smallint NOT NULL CHECK (rating BETWEEN 1 AND 5)`.
- `message text NOT NULL CHECK (char_length(message) BETWEEN 1 AND 2000)`.
- `created_at`, `updated_at timestamptz NOT NULL`.
- `UNIQUE (client_id, coach_id, week_start)`.
- Index `(client_id, week_start DESC)`.

**Service:** the week rules, using `ClientToday` for the client's date and the relationship's `started_at` converted to the client's date. A race on the unique constraint maps to the same 409.

**Tests:** Testcontainers integration tests for every endpoint and every rule above:
- coach `ACTIVE` writes, `PAUSED` reads only, `ENDED` gets 404;
- a new coach reads an old coach's review but can't edit it;
- the client reads and gets 404 on writes; ADMIN gets 404;
- Monday, future-week and before-relationship checks; a duplicate gives 409 with `existingId`;
- `canEdit`, paging and sort order;
- the cascade when a client account is deleted.

Unit tests cover the week validation.

## App

**Coach: "Weekly reviews" card on the client page**, right after the overview.
- Latest review: week label ("8–14 Dec", locale-formatted), stars, message clamped to 3 lines, and the coach's name when it isn't the viewer.
- Empty state: "No reviews yet".
- Buttons: "Write review" (only while the relationship is `ACTIVE`) and "See all".

**Write/edit dialog**
- Week dropdown: the last 12 started weeks within the relationship, newest first. Weeks the coach already reviewed are marked "reviewed", and picking one switches the dialog to editing that review.
- Default week: last week if this coach hasn't reviewed it; otherwise the most recent week they haven't reviewed; otherwise the current week.
- Five tappable stars (required) and a multiline message with a counter (required, max 2000).
- A 409 on save switches the dialog to editing the existing review.

**"Weekly reviews" page**, a route under the client: coach `/coach/clients/:clientId/reviews`, client `/reviews` (signed-in, client only, like `/progress`).
- Paged list, newest first.
- An item menu with Edit and Delete only where `canEdit` is true. Delete asks for confirmation.

**Client: "Coach's review" card on Home**, under the overview.
- The latest review (week, stars, message, coach name) and "See all", which opens the same page read-only.
- Hidden entirely when the client has no reviews.

**Shared**
- One set of widgets (review tile, stars, card, list page). Coach or client only changes the actions, like `OverviewView(isCoach)`.
- All strings in ARB (en and ro). Regenerate the API client after the contract change.

**Tests**
- Widget tests for the card (empty, latest, another coach's review, no write button when `PAUSED`), the dialog (default week, validation, 409 → edit), the list page (paging, menu only when `canEdit`) and the client Home card (hidden when empty).
- FakeApi default handlers so existing page tests keep passing.

## Out of scope

Client replies or acknowledgements, notifications, dashboard reminders for unreviewed weeks, per-area ratings and review templates.

---

# Addendum (2026-12-16): daily nutrition feedback

Added after the weekly reviews were built, before merge; it ships on the same branch. Approved in brainstorming on 2026-12-16.

## Goal

After checking what the client ate on a day, the coach gives feedback on that day: whether the client ate correctly or not, plus an optional note. The feedback can be given daily. The client sees it on their own Meals day.

## Decisions (from brainstorming)

| Topic | Choice |
|---|---|
| What the coach gives | A verdict `ON_TRACK` / `PARTLY` / `OFF_TRACK` plus an optional message (not stars) |
| Message | Optional; the verdict is required |
| Placement | A "Coach feedback" card under the day summary on the shared nutrition day screen (`DiaryDayScreen`); no marks in the week strip |
| Storage | New table `nutrition_day_review` (not a generalised review table, not columns on `food_diary`) |

## Rules

**Who can write:** the same as weekly reviews. Only the client's current coach with an `ACTIVE` relationship sets or deletes, and only their own review.
- `PAUSED`: read only. `ENDED`: no access.
- A new coach reads earlier coaches' day reviews read-only.
- The client reads all their own day reviews from any coach, read-only, also when `PAUSED`, after `ENDED` and without a coach. The client never writes.
- ADMIN: no access.
- Every access failure is 404.

**Which days**
- The day must be today or earlier in the client's time zone (`ClientToday`), else 400 `DAY_IN_FUTURE`.
- The day must be on or after the current relationship's `started_at` converted to a date in the client's zone, else 400 `DAY_BEFORE_RELATIONSHIP`.
- There is no other lower bound.
- Whether the client logged anything that day does not matter.

**Content**
- `verdict` is required: `ON_TRACK`, `PARTLY` or `OFF_TRACK`.
- `message` is optional and trimmed. Blank after trimming is stored as null.
- At most 2000 characters after trimming, counted in code points (`codePointCount`, matching the database's `char_length`). Over that is 400, field `message`, code `TOO_LONG`.

**Saving**
- `PUT` on the day creates or replaces the caller's own review (upsert). There is no 409.
- `DELETE` removes it. Nothing to delete gives 404 `NUTRITION_DAY_REVIEW_NOT_FOUND`.

**Other**
- Account deletion: `client_id` and `coach_id` are `ON DELETE CASCADE` (listed in §8.2).
- Not audited.
- Domain model: new decision #55 and a new `nutrition_day_review` entity in §8.

## API (contract-first, tag `reviews`)

**`GET /clients/{clientId}/nutrition-day-reviews?date=YYYY-MM-DD`** (`date` required)
- 200 `NutritionDayReviews`: `{ date, items: NutritionDayReview[], canWrite }`.
- `items` holds every coach's review of that day, oldest `createdAt` first.
- `canWrite` is true only for a COACH with write access (`ACTIVE`) when the day passes the day rules.

**`NutritionDayReview`**
- Fields: `id`, `day` (date), `verdict` (`NutritionVerdict` enum), `message` (string, nullable), `coach` (`Author`), `createdAt`, `updatedAt`, `canEdit`.
- `canEdit` is true when the caller is the author and a COACH with write access.

**`PUT /clients/{clientId}/nutrition-day-reviews/{date}`**
- Body `SetNutritionDayReviewRequest { verdict, message? }`. Returns 200 `NutritionDayReview`.
- Errors: 400 (`DAY_IN_FUTURE`, `DAY_BEFORE_RELATIONSHIP`, field errors `verdict` REQUIRED and `message` TOO_LONG), 404 `CLIENT_NOT_FOUND`.

**`DELETE /clients/{clientId}/nutrition-day-reviews/{date}`**
- Returns 204. Errors: 404 `CLIENT_NOT_FOUND` or `NUTRITION_DAY_REVIEW_NOT_FOUND`.

## Backend

**Package `review/`**, alongside weekly reviews:
- entity `NutritionDayReview`, plus its repository, service and controller;
- pure `ReviewDays` (`firstDay(Instant startedAt, ZoneId)`, `check(day, today, firstDay)`) with unit tests.

**Migration `V24__nutrition_day_review.sql`**
- `id uuid PK`.
- `client_id` and `coach_id`: `uuid NOT NULL REFERENCES app_user ON DELETE CASCADE`.
- `day date NOT NULL`.
- `verdict varchar(16) NOT NULL CHECK (verdict IN ('ON_TRACK','PARTLY','OFF_TRACK'))`.
- `message text NULL CHECK (message IS NULL OR char_length(message) BETWEEN 1 AND 2000)`.
- `created_at` and `updated_at`: `timestamptz NOT NULL`.
- `UNIQUE (client_id, coach_id, day)`.
- Index `(client_id, day)`.

**Upsert race:** losing the race on the unique constraint re-reads the winning row and updates it.

**Tests:** Testcontainers integration tests for:
- every access case (`ACTIVE`, `PAUSED`, `ENDED`, a new coach, the client, ADMIN);
- the future-day and before-relationship checks;
- the Auckland zone case;
- PUT creating then replacing a single row;
- blank message → null, 2000 emoji accepted, 2001 rejected;
- `canWrite` and `canEdit`;
- DELETE of nothing → 404;
- the cascade on client deletion.

## App

**A "Coach feedback" card** directly under `DaySummaryCard` in `DiaryDayScreen`. It is one widget for both roles (`asCoach`), and it reloads when the selected day changes.

**Coach**
- No own review and `canWrite` true: three verdict choices, an optional note with an `n/2000` counter, and Save (disabled until a verdict is chosen).
- Own review saved: a verdict badge (`StatusBadge` — `ON_TRACK` success, `PARTLY` warning, `OFF_TRACK` error), the note, and a menu with Edit (back to the form, prefilled) and Delete (with confirmation).
- `canWrite` false: existing reviews only. The card is hidden when there are none.
- Another coach's review: read-only with "By {name}".

**Client**
- Each coach's badge, note and "By {coach name}", read-only.
- The card is hidden when there is no feedback.

**Errors:** field errors on the note; others as the diary screen shows them.

**Strings:** all in ARB (en and ro). Romanian wording uses "feedback".

**Tests**
- Widget tests: the coach empty → form → save (PUT body has the trimmed note or null); the saved view with badge and menu; edit prefills; delete confirms; no form when `canWrite` is false; another coach's review with their name; the client card hidden when empty and read-only when present; switching day reloads.
- A FakeApi default empty response for the fixture client's own id, so existing diary tests keep passing.

## Out of scope

Verdict marks in the week strip, notifications, dashboard reasons for unreviewed days, client replies.
