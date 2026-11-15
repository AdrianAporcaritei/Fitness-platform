# Food library (built-in foods): Design

**Date:** 2026-11-14
**Status:** decisions approved by the user (2026-11-14); written spec awaiting review
**Domain model:** v0.21 (decision #44 amended, #45 added, `food_translation` gains `portion_name`)
**Scope:** about 150 common foods shipped with the app, named in Romanian and English, read-only for everyone, visible to every coach and client, with "Copy to my foods". Backend + Flutter. Builds on 5a foods (merged 2026-11-14).
**Not in this slice:** categories, barcodes / Open Food Facts, translations of coach or client foods, editing the library from the app (an admin screen), copying a coach's or a client's food.
**Delivery:** one plan, branch `feature/nutrition-food-library`, migrations V17 (schema) + V18 (data), browser check, merge.

---

## 1. Goal and success criteria

Coaches and clients should not type in eggs, rice and chicken breast by hand. They find common foods ready-made, in their language, and still add their own.

Success:
- A coach or client searching "ou" (RO) or "egg" (EN) finds "Ou întreg" / "Whole egg" with kcal, protein, carbs, fat and fibre per 100 g and a portion "1 ou (50 g)" / "1 egg (50 g)".
- Library foods show a **Library** label and cannot be edited or deleted by anyone.
- **Copy to my foods** creates an own, editable food with the same values, named in the caller's language.
- The coach's Foods page filters **All / Mine / Library**; the client's My foods page filters **Mine / Library**.
- 6b's add-food picker (later) gets the library for free through `scope=ALL`.

## 2. Decisions

| # | Question | Decision |
|---|---|---|
| 1 | Language | **RO + EN.** `food.name` / `food.portion_name` hold English (the default language, §8.1); a `food_translation` row (`locale = 'ro'`) holds the Romanian name and portion name. Responses use the language of the request (`Accept-Language`, which the app sets to its UI language), else the user's saved locale, else English; error messages keep their own rule. |
| 2 | Size and values | **About 150 common foods** (list in the plan): meat, fish, eggs, dairy, grains raw and cooked, legumes, vegetables, fruit, nuts and seeds, oils, sweets, drinks, sauces, plus a few Romanian foods. Values per 100 g from USDA FoodData Central (public domain, CC0; SR Legacy / Foundation), fibre included; Romanian specialities (telemea, cașcaval, zacuscă, mici, cozonac, …) use typical label values. Portions only where natural ("1 egg = 50 g", "1 slice = 30 g"). |
| 3 | Editing | **Read-only for everyone + "Copy to my foods"** (as global exercises, #33). |
| 4 | Timing | Separate slice after 5a. |
| 5 | Search | Matches the base (English) **or** the Romanian name, whatever the caller's language: a Romanian user typing "chicken" still finds "Piept de pui". |
| 6 | Copy name | The copy keeps the food's name in the caller's language, without a "(copy)" suffix: the owner label tells the two apart, and a suffix would need translating server-side. |
| 7 | What can be copied | **Library foods only.** Copying a coach's or a client's food is out of scope (FOOD_NOT_FOUND). |
| 7b | Carbs convention | **EU label convention: carbs exclude fibre** (what users copy from Romanian packaging into their own foods). USDA "carbohydrate, by difference" includes fibre, so the seed stores `carbs = USDA carbs − USDA fibre`. Energy then checks as 4·P + 4·C + 9·F + 2·Fib. |
| 8 | How the data ships | A Flyway data migration (V18), like the exercise seed (V5). Fixing a value later = a new migration (`UPDATE … WHERE source = 'SYSTEM' AND name = …`). |

## 3. Data model

### 3.1 `food` (unchanged)

Library foods are `source = 'SYSTEM'`, `owner_id = NULL`, `deleted_at = NULL`; the existing CHECKs already allow this. They are never deleted (6b's plans will reference them).

### 3.2 `food_translation` (new, V17)

| Column | Type | Notes |
|---|---|---|
| food_id | uuid FK → food `ON DELETE CASCADE` | |
| locale | varchar(2) | CHECK `locale IN ('ro', 'en')`; V18 writes only `ro` |
| name | varchar(120) not null | |
| portion_name | varchar(30) null | set exactly when the food has a portion (service + seed test; no cross-table CHECK) |
| | | PK `(food_id, locale)` |

Only `SYSTEM` (later `IMPORT`) foods have translations; the service never writes this table.

### 3.3 Seed (V18)

One `INSERT INTO food … VALUES` with `source = 'SYSTEM'` and English names, then one `INSERT INTO food_translation … SELECT … FROM (VALUES (english_name, ro_name, ro_portion)) JOIN food ON name AND source = 'SYSTEM'`. English library names are unique (a test checks it). No hard-coded UUIDs.

## 4. API

Contract first in `docs/api/openapi.yaml`.

- `FoodOwner` gains **`LIBRARY`** (a built-in food).
- `FoodListScope` becomes `ALL | MINE | LIBRARY` (default `ALL`):
  - `ALL`: as today **plus** library foods.
  - `MINE`: the caller's own foods (unchanged).
  - `LIBRARY`: library foods only. With `clientId` (coach) it is the same library list.
- Order: with a search, by display name then id (unchanged). Without a search: own / coach / client foods first, newest first (unchanged), then library foods by display name.
- `name` and `portionName` of a library food are in the caller's language; other foods are returned as typed.
- `PUT` / `DELETE /foods/{id}` on a library food: **404 FOOD_NOT_FOUND** (as for any food the caller does not own).
- **New `POST /foods/{id}/copy`** (COACH, CLIENT): copies a library food into a new own food (`source` COACH or CLIENT, as on create) with the localized name and portion name and the same values. 201 + `Food` (`owner = OWN`). 404 FOOD_NOT_FOUND if the id is not a library food. ADMIN 403 (existing `/foods/**` rule).

## 5. App

- `FoodTile`: owner label **Library** / **Bibliotecă** for `FoodOwner.library` (the label shows on the coach page as today, and on the client page in the Library filter).
- Coach Foods page: a filter row **All · Mine · Library** (`scope` kept in the URL as `scope=mine|library`, default all left out) between the search and the list. Library tiles: no tap action; the menu has only **Copy to my foods**.
- Client My foods: filter **Mine · Library** (local state, default Mine). Same Library tile behaviour.
- Copy: `POST /foods/{id}/copy`, then a snackbar "Copied to your foods" / "Copiat în alimentele tale" and the list reloads; on FOOD_NOT_FOUND the list reloads.
- New strings in both arb files: `foodOwnerLibrary`, `foodScopeAll`, `foodScopeMine`, `foodScopeLibrary`, `foodCopyToMine`, `foodCopied`.
- 390 px: the filter row fits (three short labels); checked in a test.

## 6. Testing

- Schema: `food_translation` PK, locale CHECK, cascade on food delete.
- Seed (`FoodLibrarySeedTest`): row count in range, every library food has a `ro` translation, English names unique, Romanian names unique, portion name present in the translation exactly when the food has a portion, and **energy consistency**: `|kcal − (4·P + 4·C + 9·F + 2·Fib)| ≤ max(20, 12 % of kcal)` for every row except a short named allow-list (alcoholic drinks, sugar alcohols), so a typo in a value fails the build.
- API (`FoodLibraryTest`): library foods in `ALL` and `LIBRARY` for coach and client (also with `clientId`), not in `MINE`; RO vs EN names and portion names by user locale and by `Accept-Language`; search by either name; order without search (own first, library by name); PUT / DELETE library → 404; copy for coach (source COACH) and client (source CLIENT) with localized name; copy of a coach's/client's/unknown food → 404; ADMIN → 403.
- App: tile Library label; coach filter changes the request `scope` and the URL; client filter; copy calls the endpoint, shows the snackbar and reloads; library tile has no edit/delete; RO filter labels at 390 px.
- Browser check: RO and EN, search both languages, copy then edit the copy, 390 px and desktop.

## 7. Risks

- **Value accuracy.** The values are written for the project from USDA FoodData Central figures, not downloaded; the energy-consistency test catches typos but not a wrong-but-consistent row. The plan lists 20 rows for the user to spot-check, and later fixes are cheap (a new migration).
- **Search cost.** ~150 extra rows; the `LEFT JOIN food_translation` and `lower(name) LIKE` stay cheap at this size. No new index.
