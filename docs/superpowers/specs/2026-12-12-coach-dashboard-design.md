# Coach dashboard — design

Second of two dashboard slices (the first, the per-client overview, merged at 24e30d4). Domain model v0.28 → v0.29, decision #53 (no entity change, no migration). Brainstormed 2026-12-12, approved section by section. The user's "Fitness App Dashboards" demo has no coach board, so this screen follows the agreed requirements only; the app keeps its own theme.

## 1. Goal

The coach's home across all their clients, answering **"who needs me?"**: a list of the clients that need attention, each with its reasons, plus a few totals and today's workouts.

- The sidebar's **Dashboard** item (inert today) becomes the coach's landing page.
- Read-only. Acting happens where it already does: the client's page (with its overview card), the booking view, the Clients page.
- Out of scope: chat, notifications, weigh-in reminders (deliberately not a reason), a per-client KPI table, configurable thresholds, any new tracking or schema change.

## 2. Who and what is counted

- Only the calling coach's own clients: `coach_client` rows of this coach with status `ACTIVE` or `PAUSED`, and this coach's `PENDING` invitations. `ENDED` clients appear nowhere.
- `PAUSED` clients count in the Clients tile only: they are never listed and add nothing to the other tiles or to Today.
- Workouts: only those this coach booked or planned for the client (`workout.coach_id` = caller, the same filter as the coach's calendar and the overview). Another coach's history is ignored.
- Every date is the **client's own** today (`ClientToday`: `app_user.timezone`, UTC when unknown or invalid), computed per client. The client's week is Monday–Sunday of their today.
- "Food logged" on a day: the client has at least one ticked meal (`meal.eaten_at` not null, any plan of the client) or at least one `food_diary_entry` that day; a `food_diary` row with only notes does not count. Eaten kcal = ticked items + extras (the diary's `DiaryTotals.eaten`).
- "On target" on a day: `|eatenKcal − targetKcal| × 10 ≤ targetKcal` (±10 %, the overview's rule, whole-number arithmetic). The target is the one in force that day (newest `valid_from` on or before it).

## 3. Attention reasons

Computed per ACTIVE client from facts loaded for that client; invitations separately. Every threshold is a named constant in `AttentionRules`.

| Type | Rule | Fields | Text (en) |
|---|---|---|---|
| `MISSED_WORKOUTS` | ≥ 1 of this coach's `PLANNED` workouts with `scheduled_date` in `[today − 14, today − 1]` (`ClientWorkoutService.MISSED_DAYS`) | `count`, `since` = earliest such date | "1 missed workout" / "{n} missed workouts" |
| `NO_FOOD_LOGGED` | The client has a target in force today, and no food logged on today, today − 1 or today − 2 (`NO_FOOD_DAYS` = 3) | `count` = 3, `since` = last day with food logged inside the read window (from `today − 14`), or null | "No food logged for 3+ days" |
| `OFF_TARGET` | Over `[today − 7, today − 1]` (`OFF_TARGET_DAYS` = 7; today excluded, it is still in progress): the days with food logged **and** a target number at least 3 (`OFF_TARGET_MIN_DAYS`), and the on-target days among them are fewer than half (`onTarget × 2 < counted`) | `count` = on-target days, `ofDays` = counted days | "On target {count} of {ofDays} days" |
| `NOTHING_SCHEDULED` | No `PLANNED` workout of this coach with `scheduled_date` in `[today, today + 6]` (`AHEAD_DAYS` = 7) | — | "Nothing scheduled this week" |
| `INVITATION_EXPIRED` | A `PENDING` `coach_invite` of this coach with `expires_at` < now (links live 7 days, `InviteService.VALIDITY`) | `since` = expiry date (UTC) | "Invitation expired" |

- A client with no reasons is not listed.
- **Order of the list:** client items before invitation items; clients by number of reasons (more first), then oldest problem first (the smallest `since` among their reasons; a client with no dated reason sorts after dated ones), then name (case-insensitive), then id. Invitations by expiry, oldest first, then name.
- The server returns the list already sorted.

## 4. Screen

```
Dashboard                                                     [⟳]
[ Clients        ] [ Workouts this week ] [ Food logged today ] [ Need attention ]
[ 12 active      ] [ 18 of 25 done      ] [ 7 of 10           ] [ 4              ]
[ 2 paused · 1 invited ]

Needs attention                         Today
 Ana Pop                                 18:00  Ana Pop · Upper body      [Done]
  [2 missed workouts] [No food 3+ days]        Dan Ilie · Legs            [To do]
 Dan Ilie
  [On target 1 of 5 days]
 maria@x.ro
  [Invitation expired]
```

- **Tiles** (one row on desktop, 2 × 2 at 390 px):
  - Clients: active count large; "N paused · N invited" below.
  - Workouts this week: `workoutsCompleted` of `workoutsScheduled`, across ACTIVE clients, each client's own Monday–Sunday. Scheduled = all of this coach's workouts dated in that week, any status (the overview's Workouts tile rule); completed = `COMPLETED` among them.
  - Food logged today: ACTIVE clients with a target today who logged food today, of ACTIVE clients with a target today. Shows "—" when nobody has a target.
  - Need attention: the number of attention items.
- **Needs attention:** one row per item: name (invitations show their label, else email), then a chip per reason. Empty list: "Everyone's on track".
- **Today:** this coach's workouts dated on each ACTIVE client's today, any status: start time (or "—"), client name, workout name, status badge (To do / In progress / Done / Skipped). Ordered by start time (untimed last), then client name, then workout creation order. Hidden when empty.
- **Layout:** desktop: tiles on top, then Needs attention and Today side by side. 390 px: one column, Needs attention before Today.
- **Taps:**
  - client row → `/coach/clients/{id}` (the client page with its overview card);
  - invitation row → the Clients page filtered to INVITED;
  - Today row → the booking view `Routes.coachBooking(…)` with a `from=dashboard` back-link, so Back returns to the dashboard.
- **Refresh:** a refresh button in the header; the data also reloads whenever the page is opened (auto-dispose provider).
- **States:** loading spinner; error with Retry; a coach with no clients and no pending invitations sees "Add your first client" with a button to Clients (tiles and lists hidden).

## 5. API (contract first: `docs/api/openapi.yaml`)

`GET /coach/dashboard` — role COACH only (CLIENT and ADMIN → 403 by the existing `/coach/**` role rule). No parameters.

```
CoachDashboard {
  clients:   DashboardClients   { active: int, paused: int, invited: int }
  week:      DashboardWeek      { workoutsCompleted: int, workoutsScheduled: int }
  foodToday: DashboardFoodToday { logged: int, withTarget: int }
  today:     [TodayWorkout { clientId: uuid, clientName: string, workout: ClientWorkoutSummary }]
  attention: [AttentionItem {
               kind: CLIENT | INVITATION,
               id: uuid,                    // client user id, or invitation id
               name: string,                // client full name; invitation label, else email
               reasons: [AttentionReason {
                 type: MISSED_WORKOUTS | NO_FOOD_LOGGED | OFF_TARGET | NOTHING_SCHEDULED | INVITATION_EXPIRED,
                 count: int | null,
                 ofDays: int | null,
                 since: date | null }] }]
}
```

- `invited` counts all of this coach's PENDING invitations (expired included), matching the Clients page.
- `ClientWorkoutSummary` is the existing schema.
- Regenerate the app client after the contract change.

## 6. Backend

New feature package `dashboard/`:

- `controller/CoachDashboardController` — `GET /coach/dashboard`, DTOs only.
- `dto/` — the response records of §5.
- `service/CoachDashboardService` — loads the coach's ACTIVE/PAUSED clients with time zones, computes each client's today, runs the batch reads once for all clients over one date window (the earliest `today − 14` to the latest `today + 6` among them), splits the rows per client, builds each client's facts and asks `AttentionRules`.
- `service/AttentionRules` — pure Java, no Spring or database: one client's facts (today, missed dates, planned dates ahead, logged days with eaten kcal, targets by day) → reasons; and the sort. Holds the constants of §3.
- `service/ClientFacts` (record) — the input of `AttentionRules`.
- `repository/DashboardClientQuery` — JDBC, only lists the coach's ACTIVE/PAUSED clients (id, name, status, time zone). The batch reads live with the features that own the tables, each taking the client ids (`IN (:ids)`) and the window:
  - `ClientWorkoutQuery.ofClients` (workout): this coach's workouts of those clients in the window (id, client, date, start time, status, creation order, plus what `ClientWorkoutSummary` needs);
  - `nutrition/repository/LoggedDaysQuery`: food-logged days with eaten kcal per client and date (ticked items + extras);
  - target repository method: targets of those clients (all rows, newest first; resolved per day in Java);
  - invite repository method: this coach's PENDING invitations (count, and the expired ones with label, email, expiry).
  A fixed number of queries regardless of how many clients (about 5-6).
- `nutrition/service/OnTarget` — `static boolean within(BigDecimal eatenKcal, int targetKcal)` (eaten kcal is a one-decimal `BigDecimal` from the diary totals, the target an `int` column; a `long` would round eaten kcal), the integer ±10 % rule, unit-tested; the dashboard uses it.
- No SecurityConfig change: the existing rule `API + "/coach/**"` → `hasRole("COACH")` already covers `/coach/dashboard`.
- `docs/domain-model.md`: v0.29, decision #53 (the rules of §2–§3), roadmap line.

## 7. App

- `Routes.coachDashboard` = `/coach/dashboard`. Coaches are redirected there from `/`, `/profile` and the client-only pages that today send them to `Routes.coachClients`. The sidebar Dashboard item navigates there and is selected on it.
- `app/lib/features/coach/dashboard/`:
  - `dashboard_repository.dart` — `DashboardRepository`, `coachDashboardProvider` (`FutureProvider.autoDispose`);
  - `coach_dashboard_page.dart` — the page and its states;
  - `dashboard_tiles.dart`, `attention_list.dart`, `today_strip.dart`;
  - `dashboard_format.dart` — reason text (ICU plurals, en and ro).
- `Routes.coachBooking` gains `from: dashboard` (back target order: plan, client page, dashboard, calendar).
- Status badge reuses the existing `StatusBadge` and workout status colours.
- New ARB keys in `app_en.arb` and `app_ro.arb`; regenerate l10n.

## 8. Edge cases

- Coach with no clients and no pending invitations → the "Add your first client" state.
- Coach with only PAUSED clients → Clients tile shows them; attention "Everyone's on track"; Today hidden; Food tile "—".
- Client with no time zone or an invalid one → UTC.
- Clients in different time zones on either side of midnight UTC → each gets their own today, week and Today rows.
- Client without any target → never `NO_FOOD_LOGGED` or `OFF_TARGET`; not counted in the Food tile.
- Target starting mid-window → days before it have no target and do not count toward `OFF_TARGET`.
- Workouts of another coach for the same client (past relationship) → ignored everywhere.
- A workout IN_PROGRESS dated yesterday → not missed (only PLANNED counts), not in Today.
- Invitation not yet expired → counted in `invited`, not listed.

## 9. Testing

- `AttentionRulesTest` (unit): each reason at its boundaries (missed on today − 14 vs today − 15 and today; food logged on today − 2 vs none for 3 days; 2 vs 3 counted days; exactly half on target is not flagged; target missing; nothing planned on today + 6 vs today + 7) and the sort (reason count, oldest `since`, undated after dated, name, invitations last).
- `OnTargetTest` (unit): exact ±10 % edges.
- `CoachDashboardTest` (integration, Testcontainers): coach sees only own clients; other coach's workouts ignored; PAUSED counted not listed; ENDED absent; a client in a far time zone gets their own today (MutableClock); expired invitation listed, valid one not; tiles' numbers; Today ordering; CLIENT and ADMIN → 403; query count independent of client count is not asserted.
- App: widget tests for each state, reason text en and ro (plurals), tap destinations (client page, Clients INVITED filter, booking with Back → dashboard), router test that a coach lands on `/coach/dashboard`, phone layout at 390 × 844 with scrolling.
