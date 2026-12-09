# Theme pass — design

Date: 2026-12-07. Status: approved in conversation (sections 1–3), awaiting spec review.

## 1. Goal

Polish the current look of the Flutter app. Keep the dark charcoal surfaces, the orange accent and Poppins (the look of `docs/design/landing` and `docs/design/coach-dashboard`). Make it consistent:

- a complete status palette (success, warning, info, error), so the orange accent means "brand / primary action" only;
- a complete `ThemeData`, so screens stop styling cards, dialogs, pop-ups, chips and controls one by one;
- a small type scale, so screens use text roles instead of hand-picked font sizes;
- a few shared widgets (`AppCard`, `StatusBadge`, `showAppSnack`), and every feature screen moved onto them;
- a contrast test that keeps every text/background pair at WCAG AA.

Success: the coach and client screens look like one product; a grep finds no `fontSize:` outside `core/theme`, no hand-built card boxes and no raw `SnackBar(` in `features/` (apart from the listed exceptions); the contrast test passes; the existing test suite stays green; the user's browser check is OK.

## 2. Scope

In scope: `app/lib/core/theme/`, new `app/lib/core/ui/`, every file under `app/lib/features/` and `app/lib/core/widgets/` that sets colours, font sizes, card boxes, badges or SnackBars, and their tests.

Out of scope:
- server, API contract, domain model, database;
- new dependencies;
- new or changed user-visible texts; the only new ARB keys are the screen-reader labels of the `showAppSnack` icon (`snackSuccess`, `snackError`, `snackInfo`, en + ro);
- layout, spacing and behaviour changes (spacing already follows a 4 px grid and stays hard-coded);
- light mode (colours stay static `AppTokens` constants; a `ThemeExtension` is only worth it once a light mode exists);
- golden/screenshot tests (font rendering differs between WSL and other machines);
- the `docs/design/meal-plan` and `docs/design/workout-dashboard` references (other apps' looks, not the brand).

## 3. Colour system

`AppTokens` (`app/lib/core/theme/tokens.dart`) keeps every current value and gains:

| Token | Value | Use |
|---|---|---|
| `successBorder` | `#2B5A3A` | border of success surfaces |
| `warning` | `#F5C04A` | warning text / icons / dots |
| `warningSurface` | `#2A2210` | warning badge and banner background |
| `warningBorder` | `#5A4614` | warning border |
| `info` | `#7AB8F5` | info text / icons |
| `infoSurface` | `#10202E` | info badge and banner background |
| `infoBorder` | `#1F3D5C` | info border |

Measured contrast (WCAG): every text colour (`text`, `textMuted`, `textSubtle`, `accent`, `errorText`, `success`, `warning`, `info`) is ≥ 4.5:1 on `background`, `surface`, `surface2` and `surface3` (lowest: `textSubtle` on `surface3`, 4.62); each status colour on its own surface is ≥ 7:1; `onAccent` on `accent` is 8.31. No existing value changes.

Meaning of the colours:
- **accent (orange):** primary actions, focus, selection, links, the brand. Not a status.
- **success:** done, on target, active.
- **warning:** needs attention but not wrong — an off-target diary day, a PAUSED relationship, a nearly full limit.
- **info:** neutral notices — locked/future day lines, hints, an INVITED client, `NoticeBanner`.
- **error:** failures and destructive actions (unchanged).

Re-mapped call sites (found in the survey; feature tasks find the rest by meaning):
- diary week dot off target (`diary_day_screen.dart` `_dots`): `accent` → `warning`;
- coach client status badge: INVITED `accent`/`accentSurface` → `info`/`infoSurface`; PAUSED `textMuted`/`surface3` → `warning`/`warningSurface`; ACTIVE stays success; ENDED stays neutral (`textSubtle`/`surface2`);
- `NoticeBanner` icon `accent` → `info`.

`accentSurface` stays for selected chips, segments and the navigation indicator.

## 4. Type scale

`buildAppTheme` sets the `TextTheme` (Poppins, colour `text` unless noted):

| Role | Size / weight | Used for |
|---|---|---|
| `displaySmall` | 28 / 600 | big numbers (kcal ring, workout stats) |
| `headlineSmall` | 24 / 600 | page titles |
| `titleLarge` | 20 / 600 | dialog titles, big section headings |
| `titleMedium` | 16 / 600 | card titles, meal-type headers |
| `titleSmall` | 14 / 600 | row titles (food, workout, client name) |
| `bodyLarge` | 16 / 400 | long body text |
| `bodyMedium` | 14 / 400 | default body text |
| `bodySmall` | 13 / 400 | secondary lines (today's 12 and 13 px text) |
| `labelLarge` | 14 / 600 | buttons |
| `labelMedium` | 12 / 500 | badges, chips, macro values |
| `labelSmall` | 11 / 500 | tiny captions (today's 10 and 11 px text) |

`app/lib/core/theme/text_styles.dart` adds an extension on `TextStyle`: `.muted` (colour `textMuted`) and `.subtle` (colour `textSubtle`). Screens write `Theme.of(context).textTheme.bodySmall!.muted`. A style that must differ (line-through for removed items, macro colours, an error colour) applies `copyWith` on top of a role, never a new `fontSize`.

Mapping rule for the migration: pick the role whose size is nearest and whose weight matches the intent (600 → title/label roles, 400 → body roles); a 10 px text becomes `labelSmall` (11). A one-pixel size change is expected and accepted.

## 5. Component themes

`buildAppTheme` (`app/lib/core/theme/app_theme.dart`) adds:

- **Card:** colour `surface`, elevation 0, 1 px `border` outline, radius `AppTokens.radius` (12), no margin.
- **Dialog:** background `surface2`, radius 16, title `titleLarge`, content `bodyMedium`.
- **Bottom sheet:** background `surface2`, top radius 16, drag handle shown, handle colour `borderStrong`.
- **SnackBar:** floating, background `surface3`, content `bodyMedium` in `text`, radius `radiusSmall`, action colour `accent`.
- **Buttons:** filled unchanged; outlined — `borderStrong` side, foreground `text`, min height 48, radius 12, `labelLarge`; text button — `accent` (unchanged); icon button — default colour `textMuted`.
- **Checkbox:** fill `accent` when selected, check colour `onAccent`; unselected outline `textMuted` 2 px; disabled: outline `textSubtle` 1 px, selected fill `borderStrong`, check `textMuted`.
- **Switch:** track `accent` when on, thumb `onAccent`; off: track `surface3`, thumb `textMuted`.
- **Segmented button / chips:** selected — background `accentSurface`, foreground `accent`; unselected — background `surface2`, foreground `textMuted`, side `border`; label `labelMedium`.
- **Navigation bar and rail:** background `surface`, indicator `accentSurface` (pill), selected icon and label `accent`, unselected `textMuted`, labels `labelMedium`.
- **Tabs:** indicator `accent`, selected label `text`, unselected `textMuted`, divider `border`.
- **Divider:** `border`, thickness 1.
- **Progress indicator:** colour `accent`, track `surface3`.
- **Tooltip / popup menu:** background `surface3`, text `bodySmall` in `text`.
- **List tile:** title `titleSmall`, subtitle `bodySmall` muted, icon colour `textMuted`.

## 6. Shared widgets (`app/lib/core/ui/`)

- **`AppCard`** — `Card` with the standard 16 px padding (overridable), optional `onTap` (ink ripple clipped to the radius), optional `color` for the rare highlighted card. Replaces `Container`/`DecoratedBox` boxes that draw a card (surface fill + border + radius).
- **`StatusBadge(kind, label)`** — pill: `kind` ∈ success, warning, info, error, neutral; text `labelMedium` w600 in the status colour on its surface, padding 10×3, radius 999. `ClientStatusBadge` and the workout done/skipped badges become thin wrappers or direct uses.
- **`showAppSnack(context, text, {kind = SnackKind.info, action})`** — shows a themed SnackBar with a 3 px left edge and an icon in the kind's colour (`check_circle_outline`, `error_outline`, `info_outline`; semantic labels `snackSuccess`/`snackError`/`snackInfo`), clearing the current SnackBar first as today's code does. Every `ScaffoldMessenger…showSnackBar(SnackBar(…))` in features becomes `showAppSnack` with the kind matching its meaning (errors → error, saved/done → success, everything else → info).

`NoticeBanner`, `FormErrorBanner` and the other `core/widgets` stay; they move onto tokens and text roles like any screen.

## 7. Rollout

Branch `feature/theme-pass`, subagent-driven, one commit per task:

1. Colours + contrast helper (`core/theme/contrast.dart`, WCAG relative-luminance formula) + contrast test; re-map the three call sites of §3.
2. Type scale, component themes, `.muted`/`.subtle`, theme tests.
3. `AppCard`, `StatusBadge`, `showAppSnack` (+ ARB keys) with widget tests.
4. Coach part 1: `features/coach/clients`, `features/client_profile`, `features/progress`, `core/widgets`.
5. Coach part 2: the rest of `features/coach` (workouts, exercises, plans, calendar) and `features/workout_results`.
6. Client: `features/home`, `features/client`, `features/auth`.
7. Nutrition: `features/nutrition` (foods, recipes, templates, coach/client plans, targets, diary).
8. Final sweep: grep checks of §1 with a written list of justified exceptions, full suites, final whole-branch review, browser check, verification notes.

Each feature task (4–7) changes styling only: `fontSize`/hand-set weights → roles; card boxes → `AppCard`; SnackBars → `showAppSnack`; badges → `StatusBadge`; accent-as-status → warning/info; ad-hoc component styling that the theme now covers is deleted. No text, layout, spacing, widget-tree structure beyond the swaps, keys or behaviour changes. Reviewers check exactly that.

## 8. Testing

- **Contrast test** (`test/core/theme/contrast_test.dart`): the helper against known WCAG values; every text colour of §3 on the four backgrounds ≥ 4.5; each status colour on its surface ≥ 4.5; `onAccent` on `accent` ≥ 4.5.
- **Theme tests** (`test/core/theme/app_theme_test.dart`): the built `ThemeData` has the text roles of §4 (size, weight, Poppins) and the component colours of §5 (card, dialog, snackbar, checkbox, segmented button, navigation).
- **Widget tests** for `AppCard` (padding, tap), `StatusBadge` (colours per kind) and `showAppSnack` (text, icon and semantics label per kind, action).
- **Existing tests** (1123) stay green. Tests that assert a colour whose meaning changed (client status badge, diary dot, notice banner) are updated to the new colour; no other test expectation changes.
- **Browser check** (Task 8): one screen per area at desktop width and at 390 px — login, coach client list (all four badges), client profile, workout editor, calendar, client home and workout logging, food library, meal plan editor, diary day (dots, ticks, extras, a pop-up), progress.
