# Theme Pass Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Polish the current dark/orange look: complete status palette, full `ThemeData` with a type scale, shared `AppCard` / `StatusBadge` / `showAppSnack`, and every feature screen moved onto them.

**Architecture:** Colours stay static `AppTokens` constants; `buildAppTheme` gains the text roles and component themes; three shared widgets live in `app/lib/core/ui/`; feature folders are migrated in four style-only tasks.

**Tech Stack:** Flutter (Material 3, dark), Riverpod, flutter_test, ARB + `flutter gen-l10n`.

**Spec:** `docs/superpowers/specs/2026-12-07-theme-pass-design.md`

## Global Constraints

- App only: no server, contract, domain-model or database change; no new dependencies.
- No new or changed user-visible texts; the only new ARB keys are `snackSuccess`, `snackError`, `snackInfo` (en + ro).
- Layout, spacing, widget keys and behaviour do not change; spacing stays hard-coded.
- Existing `AppTokens` values do not change; new tokens exactly as spec §3.
- Text roles exactly as spec §4 (Poppins); a one-pixel size change from the role mapping is accepted.
- Accent (orange) means brand / primary action / selection only, never a status.
- Generated files (`app/lib/core/api/generated/`, `app/lib/core/l10n/app_localizations*.dart`) are never hand-edited or formatted; regenerate l10n with `cd app && flutter gen-l10n`.
- Never stage `app/test/core/validation/validators_test.dart` or anything under `docs/design/`; stage named files only (no `git add -A` / `git add .`).
- Commit trailer: `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Every task ends with `cd app && flutter test` green and `flutter analyze` clean.

## Review Focus

1. 390 px width after the 12→13 px bump of secondary lines: macro rows, meal cards, client list rows and booking tiles must not overflow (a RenderFlex overflow fails `flutter test`). Tasks 4–7 run their existing narrow-width tests; Task 7 adds `macroRowFitsAt390` if no diary/meal card test pumps at 390 px.
2. Long Romanian labels in `StatusBadge` and chips (e.g. "În pauză", "Invitat", "Ratat") in tight rows: one line, ellipsis, no overflow — Task 3 `statusBadgeLongLabelEllipsizes`.
3. Pop-ups fired in quick succession (two failed saves): the new one replaces the old, never queues behind it — Task 3 `showAppSnackReplacesTheCurrentOne`.
4. Disabled controls (the diary Eaten checkbox when `mealsTickable` is false, disabled segments): still visible and clearly different from enabled — Task 2 `disabledCheckboxUsesBorderNotAccent`.
5. Tappable `AppCard`s used for navigation (client list, plans): tap and keyboard focus still work, ripple clipped to the radius — Task 3 `appCardTapRunsOnTapAndClipsInk`.

---

### Task 1: Status colours and contrast test

**Files:**
- Modify: `app/lib/core/theme/tokens.dart`
- Create: `app/lib/core/theme/contrast.dart`
- Test: `app/test/core/theme/contrast_test.dart`
- Modify: `app/lib/features/nutrition/diary/diary_day_screen.dart` (`_dots`), `app/lib/features/coach/clients/client_status_badge.dart`, `app/lib/core/widgets/notice_banner.dart` (icon colour)
- Modify tests that assert those colours: `app/test/features/nutrition/diary_day_screen_test.dart`, the client status badge / clients page test, `app/test/core/widgets/auth_widgets_test.dart` (only if it asserts the notice icon colour)

**Interfaces:**
- Produces: `AppTokens.successBorder`, `warning`, `warningSurface`, `warningBorder`, `info`, `infoSurface`, `infoBorder`; `double relativeLuminance(Color c)`, `double contrastRatio(Color a, Color b)` in `contrast.dart`.

- [ ] **Step 1: Write the failing tests** in `contrast_test.dart`:
  - `contrastRatioMatchesWcagReferences`: `contrastRatio(black, white)` ≈ 21.0 (±0.01); `contrastRatio(c, c)` == 1.0; `contrastRatio(Color(0xFF777777), white)` ≈ 4.48 (±0.01); order of arguments doesn't matter.
  - `textColoursPassAaOnEveryBackground`: for each of `text, textMuted, textSubtle, accent, errorText, success, warning, info` and each of `background, surface, surface2, surface3`: ratio ≥ 4.5 (failure message names both tokens).
  - `statusColoursPassOnTheirSurfaces`: success/successSurface, warning/warningSurface, info/infoSurface, errorText/errorSurface, accent/accentSurface ≥ 4.5; `onAccent` on `accent` ≥ 4.5.
  - `newTokensHaveSpecValues`: the seven new tokens equal spec §3 hex values.
- [ ] **Step 2: Run** `cd app && flutter test test/core/theme/contrast_test.dart` — expect FAIL (missing file/tokens).
- [ ] **Step 3: Implement** the tokens (spec §3 values, grouped with doc comments by meaning) and `contrast.dart` (WCAG 2.x: sRGB channel linearisation with the 0.04045 threshold, L = 0.2126R + 0.7152G + 0.0722B, ratio = (Lmax+0.05)/(Lmin+0.05)).
- [ ] **Step 4: Re-map the three call sites** (spec §3): `_dots` off-target `accent` → `warning` (update its doc comment); client status badge INVITED → `info`/`infoSurface`, PAUSED → `warning`/`warningSurface`; `NoticeBanner` icon → `info`. Update the tests that assert these colours, and add `pausedBadgeIsWarningInvitedIsInfo` next to the existing badge/client-list test.
- [ ] **Step 5: Run** `cd app && flutter test && flutter analyze` — all green, no issues.
- [ ] **Step 6: Commit** `feat(app): warning and info colours with a contrast test`.

### Task 2: Type scale and component themes

**Files:**
- Modify: `app/lib/core/theme/app_theme.dart`
- Create: `app/lib/core/theme/text_styles.dart`
- Test: `app/test/core/theme/app_theme_test.dart` (extend)

**Interfaces:**
- Consumes: Task 1 tokens.
- Produces: `extension AppTextStyle on TextStyle { TextStyle get muted; TextStyle get subtle; }` in `text_styles.dart`; text roles and component themes as spec §4–§5.

- [ ] **Step 1: Write the failing tests** in `app_theme_test.dart`:
  - `textRolesFollowTheScale`: table-driven over the 11 roles of spec §4 — `fontSize`, `fontWeight`, `fontFamily == 'Poppins'`, colour `AppTokens.text`.
  - `mutedAndSubtleOnlyChangeColour`: `bodySmall.muted` has colour `textMuted` and the same size/weight; `.subtle` → `textSubtle`.
  - `componentThemesUseTokens`: card (colour `surface`, elevation 0, shape side `border`, radius 12, margin zero); dialog (background `surface2`, radius 16); bottom sheet (background `surface2`, `showDragHandle` true); snackbar (behavior floating, background `surface3`); outlined button (side `borderStrong`, foreground `text`, min height 48); checkbox fill selected `accent`, check `onAccent`; segmented button selected background `accentSurface` / foreground `accent`; navigation bar & rail indicator `accentSurface`, selected icon `accent`; tab bar indicator colour `accent`; divider colour `border`; progress indicator colour `accent`, track `surface3`.
  - `disabledCheckboxUsesBorderNotAccent` (Review Focus 4): checkbox fill for `{disabled, selected}` is `borderStrong` (not `accent`); side for `{disabled}` is `border`.
- [ ] **Step 2: Run** `cd app && flutter test test/core/theme/app_theme_test.dart` — expect FAIL.
- [ ] **Step 3: Implement** `buildAppTheme`: `textTheme` roles of spec §4 (build from `base.textTheme`, set size/weight/height-neutral, then `apply(fontFamily, bodyColor, displayColor)`); component themes of spec §5 with the disabled states of Step 1; keep the existing filled/text button and input themes. `text_styles.dart` holds only the extension.
- [ ] **Step 4: Run** `cd app && flutter test && flutter analyze` — all green. Existing screen tests must not change; if one fails because a default component now looks different, fix the theme, not the test (report any exception in the task report).
- [ ] **Step 5: Commit** `feat(app): type scale and component themes`.

### Task 3: Shared widgets

**Files:**
- Create: `app/lib/core/ui/app_card.dart`, `app/lib/core/ui/status_badge.dart`, `app/lib/core/ui/app_snack.dart`
- Modify: `app/lib/core/l10n/app_en.arb`, `app/lib/core/l10n/app_ro.arb` (+ regenerated `app_localizations*.dart`)
- Test: `app/test/core/ui/app_card_test.dart`, `status_badge_test.dart`, `app_snack_test.dart`

**Interfaces:**
- Consumes: Task 1 tokens, Task 2 text roles.
- Produces:
  - `AppCard({Key? key, required Widget child, EdgeInsetsGeometry padding = const EdgeInsets.all(16), VoidCallback? onTap, Color? color})`
  - `enum StatusKind { success, warning, info, error, neutral }`; `StatusBadge(StatusKind kind, String label, {Key? key})`; `({Color fg, Color bg}) statusColours(StatusKind kind)` (neutral = `textSubtle`/`surface2`, error = `errorText`/`errorSurface`)
  - `enum SnackKind { success, error, info }`; `void showAppSnack(BuildContext context, String text, {SnackKind kind = SnackKind.info, SnackBarAction? action})`

- [ ] **Step 1: Add ARB keys** `snackSuccess` ("Success" / "Succes"), `snackError` ("Error" / "Eroare"), `snackInfo` ("Information" / "Informație"); run `cd app && flutter gen-l10n`.
- [ ] **Step 2: Write the failing tests** (use `pumpWidgetInApp`):
  - `appCardTapRunsOnTapAndClipsInk` (Review Focus 5): finds a `Card`; tapping runs `onTap`; an `InkWell` is present with `borderRadius` 12; without `onTap` no `InkWell`; default padding 16.
  - `statusBadgeUsesKindColours`: for every `StatusKind` the text colour and the decoration colour equal `statusColours(kind)`; text style is `labelMedium` w600.
  - `statusBadgeLongLabelEllipsizes` (Review Focus 2): label "În pauză temporară a relației" inside a 90 px wide `SizedBox` → no exception, `Text.maxLines == 1`, `overflow == TextOverflow.ellipsis`.
  - `showAppSnackShowsTextIconAndLabel`: per kind — text visible; icon `check_circle_outline` / `error_outline` / `info_outline` in `success` / `errorText` / `info`; `find.bySemanticsLabel` of the kind's ARB text; action button shown when given.
  - `showAppSnackReplacesTheCurrentOne` (Review Focus 3): call twice with "first" and "second", `pump` once → only "second" is found.
- [ ] **Step 3: Run** `cd app && flutter test test/core/ui` — expect FAIL.
- [ ] **Step 4: Implement** the three widgets per spec §6. `showAppSnack` calls `ScaffoldMessenger.of(context)..clearSnackBars()..showSnackBar(...)`; content is a `Row` with a 3 px left bar in the kind's colour, the icon (wrapped in `Semantics(label: …)`), and `Expanded(Text(text))`.
- [ ] **Step 5: Run** `cd app && flutter test && flutter analyze` — all green.
- [ ] **Step 6: Commit** `feat(app): AppCard, StatusBadge and showAppSnack`.

### Migration rules (Tasks 4–7)

Each migration task applies exactly these swaps in its folders and nothing else:

| Find | Replace with |
|---|---|
| `TextStyle(fontSize: …, fontWeight: …, color: …)` | the spec §4 role (nearest size, matching weight) + `.muted` / `.subtle` / `copyWith(color: …)` |
| A `Container`/`DecoratedBox` drawing a card (surface fill + border + radius) | `AppCard` (keep padding; pass `onTap` if wrapped in `InkWell`/`GestureDetector`) |
| `ScaffoldMessenger…showSnackBar(SnackBar(content: Text(x)))` | `showAppSnack(context, x, kind: …)` — error messages → `error`, saved/created/deleted → `success`, other → `info`; keep any action |
| Hand-built pill or bordered status labels | `StatusBadge` with the kind by meaning (done/active → success; missed/paused/off-target → warning; in progress/invited/locked/future → info; failed → error; skipped/ended → neutral) |
| `AppTokens.accent` used as a status | `warning` or `info` by meaning |
| Per-widget styling now covered by the theme (button/chip/segment/checkbox colours, card shapes, dialog shapes) | delete it |

Allowed exceptions (list each in the task report with file:line): `fontSize` inside a `CustomPainter`/`TextPainter`; macro colours (`macroProtein/Carbs/Fat`) on text; the kcal ring centre number may use `displaySmall` with `copyWith(fontSize:)` only if `displaySmall` doesn't fit the ring.

Every migration task has the same steps:
- [ ] **Step 1: Inventory** — `grep -rnE "fontSize|fontWeight|BoxDecoration\(|SnackBar\(|AppTokens\.accent" <folders>`; save the hit list in the task report.
- [ ] **Step 2: Apply the swaps** file by file. Widget keys, texts, padding, `SizedBox` gaps and tree order stay identical.
- [ ] **Step 3: Update tests only where a colour meaning changed** (assert the new colour); never loosen an assertion.
- [ ] **Step 4: Run** `cd app && flutter test && flutter analyze` — all green; then the inventory grep again — only the listed exceptions remain.
- [ ] **Step 5: Commit** with the task's message.

### Task 4: Coach clients, client profile, progress, core widgets

**Folders:** `app/lib/features/coach/clients/`, `app/lib/features/client_profile/`, `app/lib/features/progress/`, `app/lib/core/widgets/`
**Interfaces — Consumes:** Tasks 1–3. `ClientStatusBadge` becomes a wrapper returning `StatusBadge(kind, clientStatusLabel(...))` (kinds: ACTIVE success, INVITED info, PAUSED warning, ENDED/unknown neutral).
**Commit:** `refactor(app): coach clients, profile and progress on the theme`

### Task 5: Coach workouts and workout results

**Folders:** `app/lib/features/coach/` except `clients/`, and `app/lib/features/workout_results/`
**Notes:** calendar booking tiles keep their done/planned colours via `StatusBadge` kinds or `statusColours`; the exercise detail page's `accentSurface` stays if it marks a selected item.
**Commit:** `refactor(app): coach workouts and results on the theme`

### Task 6: Client, home and auth

**Folders:** `app/lib/features/client/`, `app/lib/features/home/`, `app/lib/features/auth/`
**Notes:** `client_workout_card.dart` `_status` → `StatusBadge` (completed success, skipped neutral, in progress info, missed warning); `set_log_row.dart` keeps `successSurface` for a logged set.
**Commit:** `refactor(app): client screens on the theme`

### Task 7: Nutrition

**Folders:** `app/lib/features/nutrition/`
**Notes:** the diary locked/future line → `StatusBadge(info)` or info-coloured text as it reads; macro colours stay; the eaten tick keeps `success`. If no existing test pumps a meal card or the diary day at 390×844, add `macroRowFitsAt390` in `app/test/features/nutrition/diary_day_screen_test.dart`: pump the diary day with the `diaryDayJson` fixture (two extras with long names) at `Size(390, 844)` → `tester.takeException()` is null (Review Focus 1).
**Commit:** `refactor(app): nutrition screens on the theme`

### Task 8: Final sweep and verification

**Files:** `docs/superpowers/plans/2026-12-09-theme-pass.md` (verification notes)

- [ ] **Step 1: Sweep greps** from `app/`:
  - `grep -rn "fontSize:" lib --include=*.dart | grep -v "lib/core/theme\|generated"` → only the exceptions listed in Tasks 4–7.
  - `grep -rn "SnackBar(" lib/features` → none.
  - `grep -rn "AppTokens.accent" lib/features` → each remaining hit is a primary action, focus or selection (list them).
- [ ] **Step 2: Full suites** — `cd app && flutter test && flutter analyze` green; `cd backend && ./mvnw test` green (unchanged, confirms nothing else moved).
- [ ] **Step 3: Final whole-branch review** (from `1139ef3`), one fix round, one re-review.
- [ ] **Step 4: Browser check by the user** — start the backend (`cd backend && ./mvnw spring-boot:run -Dspring-boot.run.profiles=local`) and Flutter web (`cd app && flutter run -d web-server --web-port 5173`); walk at desktop width and at 390 px: login; coach client list (all four badges); client profile; workout editor; calendar; client home and workout logging (status badges); food library; meal plan editor; diary day (dots, ticks, extras, one success and one error pop-up); progress.
- [ ] **Step 5: Verification notes** appended to this plan after the user's OK; commit `docs: theme pass verification notes`.

## Verification notes (2026-12-09)

**Result:** executed subagent-driven on `feature/theme-pass` (b6c1f2c..f21f77b); browser check passed (user OK, desktop and 390 px).

**Tests:** `flutter test` 1149 passing, `flutter analyze` clean on f21f77b. Backend not re-run: the branch has no backend diff against 8a0eabf.

**Reviews:** every task review clean (Task 2 and Task 4 each took one fix round). Final whole-branch review raised 11 items, all fixed in f21f77b and confirmed by the scoped re-review with no new breakage.

**Rulings:**
- Calendar month cell 132 → 134 px so "+N more" fits at text scale 1.3.
- Subagent commits carry their own model's Co-Authored-By trailer.
- `showAppSnackOn(messenger, …)` added for snacks shown after an await, instead of `mounted` guards that would drop messages.
- Non-card BoxDecorations (count pill, table-row border, invitation box, banners, logo) and brand/selection accent uses kept as exceptions.
- 12 px w600 text → labelMedium (12/500).
- w500 text maps by intent: emphasised → labelLarge/titleSmall (600), plain → body role (400); coach_shell_test unselected weight now w400.
- Superset-bordered exercise cards stay DecoratedBox (AppCard has no border colour).
- Hour-grid card radius 8 → 12.
- Size-less `TextStyle(color:)` counts as hand-built; all converted to roles.
- Week-strip planned-day dot accent → info.
- Spec §5 checkbox amended: unticked outline textMuted 2 px, disabled outline textSubtle 1 px, disabled check textMuted (spec's borderStrong outline was 1.29:1).

**Parked minors:**
- Snack colour bar is a fixed 24 px high (short on multi-line text).
- Import order in several changed files.
- StatusBadge padding differs slightly from the old 8/2 pills.
- Read-only badge uses warning for any `canWrite == false` (only PAUSED today).
- plans_page plan-row "paused" is muted text, not a warning badge.
- app_theme_test has no assertions for tooltip, tab labels, list tile, icon button and nav label styles; snack action tap untested.
