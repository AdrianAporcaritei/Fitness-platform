# Food Diary Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The client ticks planned meals as eaten and logs off-plan extras (foods and shared recipes) for today and the 7 days before. Client and coach see the eaten total against the day's target, and the planned total next to it.

**Architecture:**
- **Data:** `meal.eaten_at` is added to client plan copies. Two new JPA entities, `FoodDiary` and `FoodDiaryEntry`, live in `nutrition/entity`, with migration V22.
- **Services:**
  - `DiaryService` (in `nutrition/service`) builds the `DiaryDay`. It reuses `ClientMealDayService.day` for the plan part and the target lookup from slice 7.
  - `DiaryEntryService` owns the extras and notes.
  - `DiaryEatenService` owns the tick.
  - A pure `DiaryTotals` adds up the eaten total.
- **App:** a new `features/nutrition/diary/` folder holds the repository, providers and the `DiaryDayScreen`. The screen replaces `MealDayScreen` in the client and coach Meals pages and reuses `ClientMealCard`, `DaySummaryCard`, `showAddToMealSheet`, `showFoodAmountDialog` and `showServingsDialog`.

**Tech Stack:** Spring Boot 4.1.1 / Java 21, JPA, Flyway, PostgreSQL, Testcontainers; Flutter, Riverpod, go_router, swagger_parser client.

**Spec:** `docs/superpowers/specs/2026-12-02-food-diary-design.md` (domain model v0.27, decision #51). Read both before every task.

## Global Constraints

- **Branch and migration:** branch `feature/food-diary` from `master` (b200740). The migration is **V22** (`V22__food_diary.sql`).
- **Contract first:** change `docs/api/openapi.yaml` before code, then regenerate with `cd app && dart run swagger_parser && dart run build_runner build -d`. Never hand-edit or format `app/lib/core/api/generated/` or `app/lib/core/l10n/app_localizations*.dart`. Regenerate l10n with `flutter gen-l10n`.
- **Access:**
  - Reads use `ClientAccessPolicy.requireReadAccess`; an access failure gives 404 `CLIENT_NOT_FOUND`.
  - Writes are client-only. A `SecurityConfig` matcher gives COACH/ADMIN 403: `PUT /clients/*/meal-days/*/meals/*/eaten`, and POST/PATCH/DELETE/PUT under `/clients/*/diary/**`. GET `/clients/*/diary` and `/clients/*/diary/*` take COACH or CLIENT.
  - In the service, the client must be the caller (`caller.id().equals(clientId)`), otherwise 404 `CLIENT_NOT_FOUND`.
- **Today:** always the client's today, `ClientToday.of(clientId)`. The loggable window is `today − 7 ≤ date ≤ today`; outside it a write gets 409 `DAY_NOT_LOGGABLE`.
- **Rounding:** `BigDecimal` with `RoundingMode.HALF_UP`, 1 decimal for every nutrient and gram value. Reuse `FoodAmounts.grams` for food portions and `Nutrients` for sums.
- **Error codes:**
  - The new codes are `DAY_NOT_LOGGABLE`, `DIARY_DAY_FULL`, `DIARY_ENTRY_LOCKED` and `DIARY_ENTRY_NOT_FOUND`.
  - Reused codes: `MEAL_NOT_FOUND`, `RELATIONSHIP_NOT_ACTIVE`, `CLIENT_NOT_FOUND`, and the field codes `FOOD_NOT_ALLOWED` / `RECIPE_NOT_ALLOWED` (400 VALIDATION_FAILED, as 6b), `REQUIRED`, `OUT_OF_RANGE`, `INVALID`.
  - Each new code gets a text in `messages.properties`, `messages_ro.properties`, `app_en.arb` and `app_ro.arb`, and in `lib/core/errors/error_messages.dart` (both the code list and the switch):
    - DAY_NOT_LOGGABLE — EN "This day can't be logged."; RO "Această zi nu mai poate fi completată."
    - DIARY_DAY_FULL — EN "This day already has 60 extras."; RO "Ziua are deja 60 de extra."
    - DIARY_ENTRY_LOCKED — EN "This food or recipe is no longer available, so its amount can't change."; RO "Alimentul sau rețeta nu mai e disponibilă, deci cantitatea nu se mai poate schimba."
    - DIARY_ENTRY_NOT_FOUND — EN "This entry no longer exists."; RO "Această intrare nu mai există."
- **Ranges:**

  | Field | Range |
  |---|---|
  | quantityG (food) | 1–5000, ≤ 1 decimal |
  | portionCount (food) | 0.25–50, ≤ 2 decimals |
  | servings (recipe) | 0.25–20, ≤ 2 decimals |
  | notes | ≤ 1000 characters after trim; blank → null |

- **Other limits:** at most 60 extras per day. Range queries cover at most 62 days.
- **App:**
  - All text in RO and EN, with a decimal comma in RO via `nutritionNumber(context)`.
  - Layout works from 390 px to desktop.
  - Colours come only from `AppTokens`. The dots use `AppTokens` success/warning colours; if no warning token exists, use the one the 6b markers use.
- **Git hygiene:**
  - Never `git add -A` or `git add .`.
  - Never stage `app/test/core/validation/validators_test.dart` or `docs/design/*`, which are the user's.
  - Every commit ends with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- **Dependencies:** none new.

## Review Focus

1. **The client ticks a meal, then edits that meal's items.** The eaten total must follow the edit (it's computed from the live items, not copied at the tick), and removed items never count. Test in Task 5.
2. **Two tabs log the first extra of a day at the same time.** The client row lock must leave one `food_diary` row, with no 500 from the unique index. Test in Task 4 with `RowLockRace.runAll`.
3. **Around midnight in the client's timezone, the server's UTC date differs from the client's date.** The window uses `ClientToday`, so a client at UTC+2 logging at 00:30 local writes "today", not "tomorrow". Test in Task 3 by setting the profile timezone.
4. **The coach deletes a food or unshares a recipe after the client logged it.** The entry keeps its name and values, reads `editable: false`, an amount change gets 409 `DIARY_ENTRY_LOCKED`, and moving it to another meal or deleting it still works. Test in Task 4.
5. **The app ticks a meal and the save fails** (for example, the coach paused the relationship meanwhile). The checkbox goes back and a snackbar shows the reason. Test in Task 8.

---

### Task 1: Contract, generated client and app fixtures

**Files:**
- Modify: `docs/api/openapi.yaml`, `app/test/support/fixtures.dart`, `app/test/support/fake_api.dart` (only if new helpers are needed)
- Regenerate: `app/lib/core/api/generated/`

**Interfaces:**
- Produces these schemas:
  - `DiaryDay`, `DiaryEntry`, `DiaryEntryRequest`, `DiaryEntryPatchRequest`, `DiaryNotesRequest {notes: string|null}`, `MealEatenRequest {eaten: boolean}`;
  - `DiaryRange {from, to, days}` and `DiaryDaySummary {date, eaten: Nutrients, target: DayTarget|null}`;
  - `Meal.eatenAt` (date-time, nullable, required).
- Produces these operations:
  - `getDiaryDay`, `listDiaryDays`, `addDiaryEntry`, `patchDiaryEntry`, `deleteDiaryEntry`, `saveDiaryNotes`, `setMealEaten` (tag `food-diary`).
  - Paths, fields, nullability and error responses exactly as spec §3.
- Produces fixtures: `diaryDayJson({...})` and `diaryEntryJson({...})` in `fixtures.dart`. Existing meal fixtures gain `'eatenAt': null`.

- [ ] **Step 1:** Edit `openapi.yaml` as spec §3 says.
  - Every 4xx response lists its codes, in the style of the meal-day endpoints.
  - `DiaryEntryRequest` has `mealType` required and the others optional (the cross-field rules are described in `description`).
  - `Meal.eatenAt` documents "Set only on client plan copies; null on templates and when not ticked."
- [ ] **Step 2:** Regenerate the client. Run `cd app && flutter analyze`. Expected: no issues. Fix only hand-written code that broke (for example, fixtures missing `eatenAt`).
- [ ] **Step 3:** Add the fixtures. Run `cd app && flutter test`. Expected: all green.
- [ ] **Step 4:** Commit: `feat(contract): food diary endpoints and meal eaten flag`.

### Task 2: Schema, entities and `eatenAt` on meals

**Files:**
- Create:
  - `backend/src/main/resources/db/migration/V22__food_diary.sql`
  - `nutrition/entity/FoodDiary.java`, `nutrition/entity/FoodDiaryEntry.java`, `nutrition/entity/DiaryEntryKind.java` (`FOOD`, `RECIPE`)
  - `nutrition/repository/FoodDiaryRepository.java`, `nutrition/repository/FoodDiaryEntryRepository.java`
- Modify: `nutrition/entity/Meal.java` (`Instant eatenAt`), `nutrition/dto/MealResponse.java` and its mapping (`eatenAt`)
- Test: `SchemaConstraintsTest`, `ClientMealDaysTest`

**Interfaces:**
- Produces:
  - `FoodDiaryRepository.findByClientIdAndDate(UUID, LocalDate): Optional<FoodDiary>`, plus `findForUpdateByClientIdAndDate` (`@Lock(PESSIMISTIC_WRITE)`);
  - `FoodDiaryRepository.findByClientIdAndDateBetween(UUID, LocalDate, LocalDate)`;
  - `FoodDiaryEntryRepository.findByDiaryIdOrderByMealTypeAscPositionAscLoggedAtAsc(UUID)`, `countByDiaryId(UUID)`, `maxPosition(UUID diaryId, MealType)` (JPQL `coalesce(max(position), -1)`).
- `MealResponse.eatenAt`: an `Instant`, null for templates.

- [ ] **Step 1: Write the failing tests.**
  - In `SchemaConstraintsTest`:
    - `diaryUniquePerClientAndDate`;
    - `diaryEntryFoodNeedsQuantity`, `diaryEntryRecipeNeedsServingsOnly`, `diaryEntryRangesChecked` (quantity 0 and 5000.1, portions 0.24, servings 20.01, negative kcal);
    - `diaryEntryMealTypeAndKindChecked`;
    - `deletingFoodNullsDiaryLink`;
    - `deletingClientDeletesDiary`.
  - In `ClientMealDaysTest`: `mealCarriesEatenAt`. Set `meal.eaten_at` with `jdbc`; the day GET returns it, and an unticked meal returns null.
- [ ] **Step 2:** Run `./mvnw test -Dtest=SchemaConstraintsTest,ClientMealDaysTest`. Expected: FAIL.
- [ ] **Step 3:** Write V22 exactly as spec §2. The `meal_type` and `kind` columns use varchar + CHECK. Add the entities and repositories, and map `eatenAt` into `MealResponse`.
- [ ] **Step 4:** Run `./mvnw test`. Expected: all green.
- [ ] **Step 5:** Commit: `feat(nutrition): food diary schema and meal eaten flag`.

### Task 3: Diary day and range (reads)

**Files:**
- Create:
  - `nutrition/service/DiaryTotals.java` (pure), `nutrition/service/DiaryService.java`, `nutrition/service/DiaryWindow.java` (today and loggable)
  - `nutrition/controller/DiaryController.java`
  - `nutrition/dto/DiaryDayResponse.java`, `DiaryEntryResponse.java`, `DiaryRangeResponse.java`, `DiaryDaySummaryResponse.java`
- Modify: `common/security/SecurityConfig.java` (GET matchers)
- Test: `nutrition/DiaryTotalsTest.java` (unit), `nutrition/DiaryTest.java` (new, integration)

**Interfaces:**
- Consumes: `ClientMealDayService.day(caller, clientId, date, language)` (it throws `MEAL_DAY_NOT_FOUND` when there's no plan; catch it and use null), `DayTargetResponse`, the target lookup used by the meal day, and `ClientToday.of`.
- Produces:
  - `DiaryTotals.eaten(List<NutrientsResponse> tickedMealTotals, List<FoodDiaryEntry> extras): Nutrients`. The ticked-meal totals are `MealResponse.totals` of the meals whose `eatenAt != null` in the meal-day response (already the sum of non-removed items), so the plan rules stay in one place.
  - `DiaryWindow.today(UUID clientId): LocalDate`, `DiaryWindow.loggable(LocalDate today, LocalDate date): boolean`, `DiaryWindow.requireLoggable(UUID clientId, LocalDate date)` (throws 409 `DAY_NOT_LOGGABLE`).
  - `DiaryService.day(CurrentUser, UUID clientId, LocalDate date, String language): DiaryDayResponse` and `DiaryService.range(CurrentUser, UUID, LocalDate from, LocalDate to): DiaryRangeResponse`.
  - `DiaryEntryResponse.editable` is computed with the allowed-source rule from Task 4. Put the rule in `nutrition/service/DiarySources.java` now: `DiarySources.allowedFood(UUID clientId, Optional<UUID> currentCoachId, Food)` and `allowedRecipe(Optional<UUID> currentCoachId, Recipe)`. Tests come in Task 4.

- [ ] **Step 1: Write the failing tests.**
  - `DiaryTotalsTest`: `sumsTickedMealsAndExtras`, `untickedMealsIgnored`, `noPlanOnlyExtras`, `roundsHalfUpToOneDecimal`.
  - `DiaryTest`:
    - `clientReadsEmptyDayWithoutPlan`: `mealDay` null, `extras` empty, `planned` null, eaten all zero, `loggable` true for today;
    - `planDayCarriesMealDayAndPlanned`;
    - `eatenCountsTickedMealsAndExtras` (insert the tick and an entry with `jdbc`);
    - `targetOfTheDate`;
    - `accessMatrix`: client 200; ACTIVE and PAUSED coach 200 with `loggable` false; ENDED coach, other coach and other client 404 `CLIENT_NOT_FOUND`; admin 403;
    - `loggableWindow`: today and today−7 true; today−8 and tomorrow false;
    - `todayFollowsClientTimezone` (profile timezone so the client's today ≠ UTC today);
    - `rangeDefaultsToWeek`, `rangeOneParam400`, `rangeOver62Days400`, `rangeListsDaysWithData`.
- [ ] **Step 2:** Run `./mvnw test -Dtest=DiaryTotalsTest,DiaryTest`. Expected: FAIL.
- [ ] **Step 3:** Implement. The controller only maps DTOs, and the language comes from the same resolver the meal-day controller uses.
- [ ] **Step 4:** Run `./mvnw test`. Expected: all green.
- [ ] **Step 5:** Commit: `feat(nutrition): diary day and range`.

### Task 4: Extras and notes (writes)

**Files:**
- Create: `nutrition/service/DiaryEntryService.java`, `nutrition/dto/DiaryEntryRequest.java`, `DiaryEntryPatchRequest.java`, `DiaryNotesRequest.java`
- Modify: `DiaryController`, `SecurityConfig` (client-only writes), the message files, `DiarySources` (if needed)
- Test: `nutrition/DiaryEntriesTest.java`

**Interfaces:**
- Consumes: `DiaryWindow.requireLoggable`, `DiarySources`, `FoodAmounts.grams(...)` (5a), `Nutrients`, `DiaryService.day` (for the reply), and `CoachClientRepository.findCurrentByClientId` (current coach = ACTIVE or PAUSED link).
- Produces: `DiaryEntryService.add`, `patch`, `delete` and `saveNotes(CurrentUser, UUID clientId, LocalDate date, …, String language): DiaryDayResponse`.
- Locking order:
  1. client check;
  2. window;
  3. lock the `app_user` row of the client (add `@Lock(PESSIMISTIC_WRITE) Optional<AppUser> findForUpdateById(UUID)` to `AppUserRepository`);
  4. find-or-create `food_diary`;
  5. validate the sources;
  6. write.

- [ ] **Step 1: Write the failing tests** in `DiaryEntriesTest`:
  - `addFoodByGrams`: 150 g of a food with 52.3 kcal/100 g → kcal 78.5 (HALF_UP); `name` in the client's language.
  - `addFoodByPortions`: 2 portions of 30 g → `quantityG` 60.0, `portionCount` 2.
  - `addRecipeByServings`: 1.5 servings → per-serving × 1.5.
  - `validation`: both or neither of `foodId`/`recipeId` → `foodId` INVALID; both amounts → `quantityG` INVALID; portions on a food without a portion size → `portionCount` INVALID; servings on a food → INVALID; edges 1, 5000, 0.25, 50, 0.25, 20 accepted, and 0.9, 5000.1, 0.24, 50.01, 20.01 → OUT_OF_RANGE.
  - `notAllowedSources`: another coach's food, a deleted food, an unshared recipe, and the coach's food after the link ENDED → 400 `FOOD_NOT_ALLOWED` / `RECIPE_NOT_ALLOWED`; a library food and an own food stay OK after ENDED.
  - `endedClientStillLogs` (an extra and notes after the link ENDED).
  - `dayFullAt60`: 60 inserted, the 61st → 409 `DIARY_DAY_FULL`.
  - `patchRecalculates`; `patchMoveAppendsToNewType`.
  - `lockedEntry`: delete the food → GET shows `editable` false; amount patch → 409 `DIARY_ENTRY_LOCKED`; `mealType` patch OK; delete OK.
  - `deletingUsedFoodAllowed` (the foods API DELETE succeeds and the entry keeps its name and values).
  - `entryOfOtherDayOrClient404` (`DIARY_ENTRY_NOT_FOUND`).
  - `windowEnforced` (today−8 and tomorrow → 409 `DAY_NOT_LOGGABLE` for POST, PATCH, DELETE and notes).
  - `coachAndAdminWrites403`.
  - `notes`: save, trim, blank → null, 1001 → `notes` OUT_OF_RANGE.
  - `firstWritesRace`: `RowLockRace.runAll` with two POSTs on an empty day → both 200 and one `food_diary` row.
- [ ] **Step 2:** Run `./mvnw test -Dtest=DiaryEntriesTest`. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run `./mvnw test`. Expected: all green.
- [ ] **Step 5:** Commit: `feat(nutrition): diary extras and day notes`.

### Task 5: Eaten tick

**Files:**
- Create: `nutrition/service/DiaryEatenService.java`, `nutrition/dto/MealEatenRequest.java`
- Modify: `DiaryController` (or a small `MealEatenController`), `SecurityConfig`
- Test: `nutrition/DiaryEatenTest.java`

**Interfaces:**
- Consumes:
  - `ClientMealEditGuard.lock(caller, clientId, planId, notFound)` for the ACTIVE check and the plan lock. Don't call `checkWindow`; use `DiaryWindow.requireLoggable` instead.
  - `MealPlanDays.planIdOfMeal`, or the existing query that finds a meal's plan for a client. Use the 6b one; add it to `MealPlanDayRepository` if missing.
- Produces: `DiaryEatenService.set(CurrentUser, UUID clientId, LocalDate date, UUID mealId, boolean eaten, String language): DiaryDayResponse`. Ticking sets `eaten_at = now()` only if it was null (idempotent); unticking sets null.

- [ ] **Step 1: Write the failing tests** in `DiaryEatenTest`:
  - `tickAndUntick`.
  - `tickIsIdempotent` (`eatenAt` unchanged on the second tick).
  - `mealOfOtherDateClientOrTemplate404` (`MEAL_NOT_FOUND`).
  - `tickNeedsActiveRelationship` (PAUSED, ENDED → 409 `RELATIONSHIP_NOT_ACTIVE`).
  - `tickWorksSevenDaysBack` (outside the 6b DAY_LOCKED window).
  - `tickOutsideWindow409`.
  - `eatenFollowsLaterEdit`: tick, then the client changes an item's grams via the 6b PATCH, then the diary eaten total changes accordingly.
  - `removedItemsNotCounted`.
  - `coachTick403`.
- [ ] **Step 2:** Run `./mvnw test -Dtest=DiaryEatenTest`. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run `./mvnw test`. Expected: all green.
- [ ] **Step 5:** Commit: `feat(nutrition): tick planned meals as eaten`.

### Task 6: App repository and providers

**Files:**
- Create: `app/lib/features/nutrition/diary/diary_repository.dart`
- Modify: `app/lib/features/nutrition/client_plans/meal_day_screen.dart` or the 6b write helpers (invalidate the diary after a plan edit), `lib/core/errors/error_messages.dart`, the ARB files
- Test: `app/test/features/nutrition/diary_repository_test.dart`

**Interfaces:**
- Produces:
  - `class DiaryRepository` with:
    - `day(String clientId, DateTime date) → Future<DiaryDay>`;
    - `range(String clientId, {DateTime? from, DateTime? to}) → Future<DiaryRange>`;
    - `setEaten(String clientId, DateTime date, String mealId, bool eaten) → Future<DiaryDay>`;
    - `addEntry(String clientId, DateTime date, DiaryEntryRequest) → Future<DiaryDay>`;
    - `patchEntry(String clientId, DateTime date, String entryId, DiaryEntryPatchRequest) → Future<DiaryDay>`;
    - `deleteEntry(String clientId, DateTime date, String entryId) → Future<DiaryDay>`;
    - `saveNotes(String clientId, DateTime date, String? notes) → Future<DiaryDay>`.
  - Providers: `diaryRepositoryProvider`, `diaryDayProvider` (autoDispose family on `(String clientId, DateTime date)`) and `diaryRangeProvider` (autoDispose family on `(String clientId, DateTime weekStart)`).
  - Dates are sent as `isoDate(date)`.
- After any 6b meal-day write inside the diary screen, `ref.invalidate(diaryDayProvider)` runs alongside the existing `clientMealDayProvider` invalidation.

- [ ] **Step 1: Write the failing tests:** each method hits the right method and path on `FakeApi` and sends the right body. The four new error codes map to their texts in EN and RO.
- [ ] **Step 2:** Run `flutter test test/features/nutrition/diary_repository_test.dart`. Expected: FAIL.
- [ ] **Step 3:** Implement, adding the ARB error texts from Global Constraints and running `flutter gen-l10n`.
- [ ] **Step 4:** Run `flutter test` and `flutter analyze`. Expected: green and clean.
- [ ] **Step 5:** Commit: `feat(app): diary repository and providers`.

### Task 7: Diary day screen (extras, notes, locked days)

**Files:**
- Create:
  - `app/lib/features/nutrition/diary/diary_day_screen.dart` (same constructor as `MealDayScreen`: `clientId`, `date`, `onDateChanged`, `asCoach`, `headerAction`)
  - `diary_extra_row.dart`, `diary_note_field.dart`
- Modify: `client/client_meals_page.dart` and `coach/coach_client_meals_page.dart` (use `DiaryDayScreen`), `client_plans/day_summary_card.dart` (optional `Nutrients? planned` → muted "Planned {kcal} kcal" line), the ARB files
- Test: `app/test/features/nutrition/diary_day_screen_test.dart` (+ `diary_day_support.dart`), and update `client_meals_page_test.dart` and `coach_client_meals_page_test.dart`

**Interfaces:**
- Consumes: Task 6 providers; `ClientMealCard` (unchanged 6b editing); `showAddToMealSheet(context)` → `AddFood` / `AddRecipe`; `showFoodAmountDialog`; `showServingsDialog`; `WeekStrip`.
- Strings (EN / RO):

  | Key | EN | RO |
  |---|---|---|
  | `diaryBreakfast` | Breakfast | Mic dejun |
  | `diaryLunch` | Lunch | Prânz |
  | `diaryDinner` | Dinner | Cină |
  | `diarySnack` | Snack | Gustare |
  | `diaryAdd` | Add | Adaugă |
  | `diaryChangeAmount` | Change amount | Schimbă cantitatea |
  | `diaryMoveTo` | Move to… | Mută la… |
  | `diaryDelete` | Delete | Șterge |
  | `diaryPlanned` | Planned {kcal} kcal | Planificat {kcal} kcal |
  | `diaryLocked` | This day can no longer be changed | Această zi nu mai poate fi modificată |
  | `diaryFuture` | You can log this day once it starts | Poți completa ziua când începe |
  | `diaryNote` | Note for the day | Nota zilei |
  | `diaryServings` | {count} servings | {count} porții de rețetă |
  | `diaryPortions` | {count} portions · {grams} g | {count} porții · {grams} g |

- [ ] **Step 1: Write the failing widget tests:**
  - `noPlanDayShowsFourSectionsWithAdd`.
  - `planDayShowsMealCardsInTheirSectionsAndPlannedLine`.
  - `extrasListedWithAmountAndKcal` (grams, portions, servings; RO decimal comma).
  - `addFoodByGrams`, `addFoodByPortions`, `addRecipeByServings` (each POSTs the right body and the screen shows the returned day).
  - `changeAmount`, `moveToDinner`, `deleteExtra`.
  - `lockedEntryDisablesChangeAmountButMoveWorks`.
  - `pastLockedDayHidesControlsAndShowsLine`, `futureDayShowsFutureLine`.
  - `dayNotLoggableErrorReloadsDay`.
  - `noteSavesOnBlurOnlyWhenChanged`; `noteSaveErrorShowsSnackbar`.
  - `renderInRomanian`.
- [ ] **Step 2:** Run `flutter test test/features/nutrition/diary_day_screen_test.dart`. Expected: FAIL.
- [ ] **Step 3:** Implement. Hide an empty section on a non-loggable day when it has no planned meal.
- [ ] **Step 4:** Run `flutter test` and `flutter analyze`. Expected: green and clean.
- [ ] **Step 5:** Commit: `feat(app): food diary day screen with extras and notes`.

### Task 8: Eaten ticks, coach view and week dots

**Files:**
- Modify: `diary/diary_day_screen.dart`, `client_plans/client_meal_card.dart` (optional `eaten` header slot, a checkbox or a read-only ✓), `client_plans/week_strip.dart` (optional `Map<DateTime, Color> dots`), `coach/coach_client_meals_page.dart`, the ARB files (`diaryEaten` "Eaten" / "Mâncat", `diaryTickNeedsCoach` "Ticking meals needs an active coach" / "Bifarea meselor cere un coach activ")
- Test: `diary_day_screen_test.dart`, `client_meal_card_test.dart`, `client_meal_week_strip_test.dart`, `coach_client_meals_page_test.dart`

**Interfaces:**
- Consumes: `DiaryRepository.setEaten`, `diaryRangeProvider`.
- The dot colour is `AppTokens` success when `|eaten.kcal − target.kcal| ≤ 0.10 × target.kcal`, the warning colour otherwise, and no dot without a target or data.

- [ ] **Step 1: Write the failing widget tests:**
  - `tickUpdatesAtOnceAndSaves`.
  - `tickErrorRollsBackWithSnackbar` (409 `RELATIONSHIP_NOT_ACTIVE`).
  - `tickDisabledWithoutActiveCoach` (hint shown).
  - `coachSeesReadOnlyTickAndNoDiaryControls` (no + Add, no ⋮ on extras, no note field, the note text visible; 6b meal editing for the coach still present on editable days).
  - `coachWeekStripDots` (green within 10 %, amber outside, none without target).
- [ ] **Step 2:** Run the four test files. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run `flutter test` and `flutter analyze`. Expected: green and clean.
- [ ] **Step 5:** Commit: `feat(app): eaten ticks and coach diary view`.

### Task 9: Finish

- [ ] **Step 1:** Run both full suites, `cd backend && ./mvnw test` and `cd app && flutter test && flutter analyze`, and record the counts.
- [ ] **Step 2:** Do a whole-branch review (`superpowers:requesting-code-review`) against the spec and this plan. Fix the Important findings in one wave, then re-review.
- [ ] **Step 3:** Hand over to the user for a browser check. Start the backend with the `local` profile and Flutter web on port 5173. Walkthrough:
  1. As a client on a plan day: tick Breakfast, and the eaten total rises; change a ticked item's grams, and the total follows.
  2. Add an extra apple by grams, a snack by portions and a shared recipe by servings; move one, delete one.
  3. Open a day without a plan: add an extra and write a note.
  4. Open 8 days back (locked line) and tomorrow (future line).
  5. As the coach, open the client's Meals: read-only diary, ticks shown, note visible, week dots.
  6. At 390 px width, the sections and extra rows fit.
- [ ] **Step 4:** After the user's OK, append verification notes (the counts, rulings, parked minors) to this plan. Commit: `docs: food diary verification notes`.

## Verification notes (2026-12-07)

- Suites on 57fe18d: backend 972 tests, 0 failures, 0 errors; Flutter 1123 tests pass; `flutter analyze` clean. V22 applies on the local database.
- Task reviews: Tasks 1–3, 5–7 clean first time; Task 4 (service-level client-only check, locked-recipe tests) and Task 8 (ticks blocked on today−7…today−2 → `mealsTickable`) each needed one fix round.
- Final whole-branch review (opus): ready after fixes, 0 Critical, 1 Important (I1: snapshot overflow of `numeric(6,1)` on big recipe extras gave 500 → now 400 OUT_OF_RANGE). Fixed in 57fe18d with M1 (domain-model lines), M2 (ICU plurals for servings/portions), M3 (failed note save retried), the spec §5 snackbar wording and M4. Scoped re-review: all addressed.
- User decision M4 ("Include past ticks"): eaten totals (day and range) count meals ticked on any of the client's plans, including a previous coach's; `mealDay`, `planned` and `mealsTickable` stay limited to the plan visible to the caller. Recorded in #51 and spec §4.
- Browser check by the user against the Task 9 walkthrough: OK.

### Rulings
- Diary refresh after 6b writes moved from Task 6 to Task 7; 6b meal-card editing extracted to `client_plans/meal_card_actions.dart` and `MealDayScreen` deleted (tests moved).
- The week strip keeps the 6b planned-day markers.
- `OpenApiContractCoverageTest` was allowed to stay red until Task 5 landed the last diary endpoint.
- Amount/source validation reuses the 5a/6b field codes (ONE_FIELD, REQUIRED, ONE_AMOUNT, NO_PORTION, NOT_ALLOWED, OUT_OF_RANGE, FOOD_NOT_ALLOWED, RECIPE_NOT_ALLOWED) instead of a generic INVALID.
- POST entries returns 201 (contract); a blank note on a day without a diary row creates no row.
- New ARB key `diaryPortionUnit` for the portion toggle when changing an entry.
- On a client's non-loggable day the diary locked/future line replaces the 6b lock note; a read-only empty day shows "No meal plan for this day".
- Server field errors arrive as snackbars after the amount dialog closes (as 6b); dialogs validate ranges locally.
- The off-target week dot uses `AppTokens.accent` until the theme pass adds a warning colour.
- `DiaryDay.mealsTickable` (server-computed) drives the Eaten checkbox and the "needs an active coach" hint.

### Parked minors
- Two quick ticks where the first save fails: the rollback briefly unticks the second.
- A tick can briefly show stale data right after a quick 6b edit (self-heals).
- Meals are grouped by meal type, not plan order (per spec).
- Deleting the last extra or clearing the note leaves an empty `food_diary` row (listed as a 0-eaten day, no dot).
- A locked entry patch with amount + meal type rejects the move too.
- `DIARY_DAY_FULL` is checked after body validation; `range()` calls `visiblePlans` only for its access check.
- Test gaps: `mounted` checks after dialog awaits, the diary invalidations in `client_meal_plans_card` / `nutrition_target_card`, ended coach A's 404 in the M4 test, some DB CHECK edges.
- Style: a few inline fully-qualified names, import order in three tests, one doc line over 80 columns, `diary_day_screen.dart` ~500 lines.
