# Domain Model – Fitness Platform (v0.23)

Identificatorii (tabele, câmpuri) sunt în engleză, descrierile în română.
**Statut:** v0.40 – actualizat după deciziile din secțiunea 9 (ultimele: #43, compoziția corporală; #44, alimente, rețete și planuri alimentare; #45, biblioteca de alimente; #46, ingredientele rețetelor; #47, șabloanele de plan alimentar; #48, planurile alimentare ale clienților; #49, modificările din planul clientului; #50, ținta nutrițională; #51, jurnalul alimentar; #52, prezentarea clientului; #53, tabloul coach-ului; #54, review-urile săptămânale; #55, feedback-ul zilnic pe alimentație; #56, chatul coach–client; #57, ștergerea contului de client; #58, notificările în aplicație; #59, sarcinile coach-ului; #60, termenii și acordul pentru date de sănătate; #61, zona de administrare; #62, ștergerea unui client de către admin; #63, autentificarea în doi pași pentru admin; #64, avertismentul când parola e cunoscută; #65, profilul de cont). Întrebările rămase deschise sunt în secțiunea 10.

---

## 1. Convenții generale

| Subiect | Decizie |
|---|---|
| ID-uri | `UUID` (`id uuid primary key`) |
| Timp | `timestamptz`, stocat în UTC; conversia la fusul orar în client |
| Câmpuri comune | `created_at`, `updated_at` pe toate tabelele; `deleted_at` (soft delete) doar pe conținutul gestionat de coach (exerciții, șabloane, rețete). **Datele clientului se șterg definitiv la ștergerea contului** (vezi 8.2) |
| Unități | Sistem metric în DB (`kg`, `cm`, `g`, `kcal`); conversia în UI |
| Enum-uri | `varchar` + `CHECK` (mai ușor de migrat decât tipurile enum native) |
| Nume tabele | `snake_case`, singular. **`USER` este cuvânt rezervat în PostgreSQL → tabela se numește `app_user`** |
| Migrări | Doar Flyway. `ddl-auto` = `validate` |
| Valori nutriționale | **Doar macro** (kcal, proteine, carbohidrați, grăsimi), per 100 g în `food`; la logare se salvează *snapshot* |
| Planuri finalizate | **Imutabile**: ce a finalizat clientul nu se mai modifică (vezi 7.1) |
| Offline mobil | Nu este necesar |
| Limbi | Română și engleză (`app_user.locale` = `ro` / `en`); vezi 8.1 |
| Storage fișiere | Doar pozele de progres (S3-compatibil; MinIO local). Fără atașamente în mesaje |
| Timp real | WebSocket pentru mesagerie (și notificări în aplicație) |

---

## 2. Identitate și relația coach–client

Un utilizator are **un singur rol** (`COACH`, `CLIENT` sau `ADMIN`). Un client are **un singur coach activ**. Nu există organizații.

### app_user
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| email | varchar | stocat cu litere mici: `CHECK (email = lower(email))`, index unic |
| password_hash | varchar | BCrypt (`DelegatingPasswordEncoder`) |
| role | varchar | `COACH`, `CLIENT`, `ADMIN` (CHECK) |
| first_name, last_name | varchar | |
| avatar | varchar(40), null | cheia unui avatar inclus în aplicație, ex. `coach-bear` (decizia #65); `CHECK (avatar ~ '^[a-z0-9_-]{1,40}$')`; null = inițialele |
| locale | varchar | `ro` sau `en` (CHECK); setat la înregistrare |
| timezone | varchar | nume IANA, validat în service; setat la înregistrare |
| status | varchar | `PENDING`, `ACTIVE`, `SUSPENDED` (CHECK) |
| email_verified_at, last_login_at | timestamptz, null | |

**Semnificația `status`:**
- `PENDING` – emailul nu este verificat; utilizatorul se poate autentifica (restricțiile: coach-ul `PENDING` nu poate crea invitații; clientul `PENDING` nu are restricții, doar un banner).
- `ACTIVE` – emailul este verificat.
- `SUSPENDED` – accesul se încheie imediat (decizia #61): nu se poate autentifica și nu poate reîmprospăta sesiunea, access token-urile deja emise sunt respinse, socket-urile de chat se închid, iar `refresh_token`-urile sunt revocate. Verificarea emailului unui utilizator `SUSPENDED` setează `email_verified_at`, dar statusul rămâne `SUSPENDED`.

### user_consent
Dovada că utilizatorul a acceptat textele legale (decizia #60).

| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK → app_user | `ON DELETE CASCADE` |
| type | varchar | `TERMS`, `HEALTH_DATA` (CHECK) |
| version | varchar | versiunea textelor acceptate (o dată, ex. `2026-12-23`) |
| locale | varchar | limba contului la acceptare: `ro` / `en` |
| accepted_at | timestamptz | |

Unic pe `(user_id, type, version)`; rândurile nu se modifică.

### coach_profile (1–1 cu app_user, role = COACH)
| Câmp | Tip | Note |
|---|---|---|
| user_id | uuid PK/FK → app_user | |
| bio | text, null | |
| specializations | text[] | |

### coach_client
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| coach_id | uuid FK → app_user | |
| client_id | uuid FK → app_user | |
| status | varchar | `ACTIVE`, `PAUSED`, `ENDED` (CHECK); `INVITED` a fost eliminat (decizia #26) |
| invited_at, started_at, ended_at | timestamptz | `invited_at` = momentul creării invitației folosite; `started_at` se setează la legare; `ended_at` la încheiere |

**Constrângeri:**
- Partial unique index `ON coach_client (client_id) WHERE status IN ('ACTIVE','PAUSED')` → un client are cel mult o relație curentă. Istoricul (`ENDED`) se păstrează.
- Index pe `coach_id`.

**Tranziții:** `ACTIVE ↔ PAUSED` și `ACTIVE | PAUSED → ENDED`. `ENDED` este final. Orice altă tranziție → `409 INVALID_RELATIONSHIP_TRANSITION`.

**Semnificația `PAUSED`:** relația numără în continuare ca „singurul coach curent" al clientului. Coach-ul păstrează acces **doar pentru citire** la datele clientului, nu poate atribui lucruri noi, iar chatul rămâne deschis.

**Încheierea relației:** coach-ul **sau** clientul poate încheia relația (`ENDED`); doar coach-ul poate pune în pauză / relua (`PAUSED` / `ACTIVE`). După `ENDED`, coach-ul nu mai are niciun acces la datele clientului.

### coach_invite
Invitație personală, cu un singur cod, prin care un client se înregistrează la un coach (deciziile #26, #32). Coach-ul „adaugă un client" (nume + email) → se creează o invitație; în lista coach-ului, invitațiile în așteptare apar cu starea `INVITED` (derivată, nu stocată în `coach_client`).
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| coach_id | uuid FK → app_user | |
| code_hash | varchar, unique | SHA-256 (hex, litere mici) al codului normalizat |
| label | varchar(100), null | numele invitatului (ex. „Maria Pavel"); obligatoriu prin API din #32, null doar la invitațiile mai vechi |
| email | varchar(254), null | emailul invitatului, litere mici (`CHECK (email = lower(email))`); informativ: clientul se poate înregistra cu alt email; null doar la invitațiile mai vechi |
| status | varchar | `PENDING`, `USED`, `REVOKED` (CHECK) |
| expires_at | timestamptz | creare + 7 zile |
| used_at | timestamptz, null | |
| used_by_client_id | uuid, null FK → app_user | `ON DELETE SET NULL` |

- Cod: 10 caractere Crockford base32 (fără `I`, `L`, `O`, `U`), afișat `XXXXX-XXXXX`; normalizat (majuscule, fără liniuțe și spații) înainte de hash. Link: `{APP_BASE_URL}/join/{code}`.
- Codul în clar se întoarce o singură dată, la creare sau la regenerare; nu se stochează.
- **Regenerare:** doar pentru o invitație `PENDING` (inclusiv expirată); păstrează rândul (`id`, `created_at`), generează un cod nou (hash nou, vechiul link nu mai funcționează) și resetează `expires_at` = acum + 7 zile.
- **Anulare:** doar pentru o invitație `PENDING` (inclusiv expirată) → `REVOKED`; rândul rămâne.
- **Duplicate:** la adăugare se verifică doar datele coach-ului: o invitație `PENDING` neexpirată cu același email → `409 INVITE_ALREADY_PENDING`; un client curent (`ACTIVE`/`PAUSED`) cu același email → `409 ALREADY_YOUR_CLIENT`. Nu se dezvăluie existența altor conturi.
- Coach-ul `PENDING` nu poate adăuga clienți și nu poate regenera invitații; poate anula.
- Expirarea se deduce din `expires_at`: API-ul raportează `EXPIRED` pentru o invitație `PENDING` expirată; valoarea nu se stochează.
- O invitație `PENDING` al cărei coach nu este `ACTIVE` (ex. `SUSPENDED`) nu poate fi folosită: previzualizarea, înregistrarea clientului și legarea întorc `409 COACH_UNAVAILABLE`, iar invitația rămâne `PENDING` (redevine utilizabilă dacă coach-ul e reactivat și invitația n-a expirat).

### refresh_token
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK → app_user | `ON DELETE CASCADE` |
| token_hash | varchar, unique | SHA-256 |
| family_id | uuid, index | o familie per autentificare |
| expires_at | timestamptz | emitere + 30 zile; fiecare rotație emite încă 30 de zile |
| revoked_at | timestamptz, null | |
| replaced_by_id | uuid, null FK → refresh_token | |

Reutilizarea unui token deja rotat revocă întreaga familie.

### user_action_token
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK → app_user | `ON DELETE CASCADE` |
| purpose | varchar | `EMAIL_VERIFICATION` (48 h), `PASSWORD_RESET` (1 h), `EMAIL_CHANGE` (1 h) (CHECK) |
| new_email | varchar(320), null | adresa de confirmat (decizia #65); litere mici (CHECK); setată dacă și numai dacă `purpose = 'EMAIL_CHANGE'` (CHECK) |
| token_hash | varchar, unique | SHA-256 |
| expires_at | timestamptz | |
| used_at | timestamptz, null | |

Emiterea unui token marchează ca folosite tokenurile anterioare nefolosite ale aceluiași utilizator și scop. Tokenurile (refresh și action) sunt 32 de octeți `SecureRandom`, base64url fără padding.

### user_two_factor  *(autentificarea în doi pași, decizia #63)*
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| user_id | uuid, unique, FK → app_user | `ON DELETE CASCADE` |
| secret_encrypted | varchar(200) | cheia aplicației de autentificare: AES-256-GCM, legată de `user_id`; Base64 din nonce + text cifrat |
| enabled_at | timestamptz, null | null = neconfirmată încă, nu se aplică la autentificare |
| last_used_step | bigint, null | perioada de 30 s a ultimului cod acceptat; se acceptă doar una ulterioară |
| password_warned_at | timestamptz, null | ultimul avertisment „parola ta e cunoscută” (decizia #64); se golește la schimbarea parolei |
| created_at, updated_at | timestamptz | |

### two_factor_backup_code
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK → app_user | `ON DELETE CASCADE` |
| code_hash | varchar(64) | HMAC-SHA256 al codului normalizat; unic pe `(user_id, code_hash)` |
| used_at | timestamptz, null | |
| created_at | timestamptz | |

Ambele chei de protecție se derivă din secretul de server `TWO_FACTOR_KEY`. Oprirea autentificării în doi pași șterge rândurile din ambele tabele.

### unfinished_sign_in  *(parola corectă, pasul al doilea neterminat; decizia #64)*
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK → app_user | `ON DELETE CASCADE` |
| ip | varchar(45) | adresa de rețea; unic pe `(user_id, ip)` |
| started_at | timestamptz | prima încercare de la acea adresă |

Rândurile trăiesc câteva minute: se șterg când autentificarea se termină de la aceeași adresă, când se schimbă parola sau după ce au fost verificate.

---

## 3. Profil client

### client_profile (1–1 cu app_user, role = CLIENT)
| Câmp | Tip | Note |
|---|---|---|
| user_id | uuid PK/FK → app_user | |
| birth_date | date | necesar pentru formulele BMR; vârsta 14–100 |
| sex | varchar | `MALE`, `FEMALE`; necesar pentru formulele BMR |
| height_cm | numeric(4,1) | 100.0–250.0 |
| activity_level | varchar | `SEDENTARY`, `LIGHT`, `MODERATE`, `ACTIVE`, `VERY_ACTIVE` |
| bmr_formula | varchar | formula aleasă pentru acest client (vezi `calculation`); implicit `MIFFLIN_ST_JEOR`; **o schimbă doar coach-ul** (decizia #34) |
| dietary_preference | varchar, null | `VEGETARIAN`, `VEGAN`, `PESCATARIAN` |
| created_at, updated_at | timestamptz | |

Rândul se creează la prima salvare (de client sau de coach-ul cu relație `ACTIVE`), nu la înregistrare.

### medical_info  *(simplificat: informații generale, ex. accidentări)*
Câmp de informații generale utile antrenorului. **Nu** se colectează date medicale personale detaliate. Vizibil doar clientului și coach-ului curent.
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| client_id | uuid FK → app_user, `ON DELETE CASCADE` | nu → `client_profile`: notele pot exista înaintea profilului |
| type | varchar | `INJURY`, `LIMITATION`, `OTHER` |
| description | varchar(500) | text liber, scurt |
| since_date | date, null | nu în viitor |
| active | boolean | |
| created_by | uuid, null FK → app_user, `ON DELETE SET NULL` | autorul; null = contul autorului a fost șters |
| created_at, updated_at | timestamptz | |

**Reguli (decizia #34):** clientul și coach-ul cu relație `ACTIVE` adaugă note. Doar autorul editează o notă; oricare dintre ei poate schimba `active` (în ambele sensuri). Notele nu se șterg (doar odată cu contul). În aplicație apar ca „note de sănătate".

### goal
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| client_id | uuid FK → app_user, `ON DELETE CASCADE` | |
| type | varchar | `WEIGHT_LOSS`, `MUSCLE_GAIN`, `MAINTENANCE`, `PERFORMANCE`, `CUSTOM` |
| description | varchar(200), null | obligatoriu pentru `CUSTOM` |
| start_value, target_value, unit | numeric, numeric, varchar | toate trei completate sau toate null; `unit`: `KG`, `CM`, `PERCENT` |
| target_date | date, null | |
| status | varchar | `ACTIVE`, `ACHIEVED`, `ABANDONED`; `ACHIEVED` și `ABANDONED` sunt finale |
| set_by | uuid, null FK → app_user, `ON DELETE SET NULL` | autorul; null = contul autorului a fost șters |
| created_at, updated_at | timestamptz | |
| closed_at | timestamptz, null | setat când statusul iese din `ACTIVE` |

**Reguli (decizia #34):** clientul și coach-ul cu relație `ACTIVE` adaugă obiective. Doar autorul editează un obiectiv activ; oricare dintre ei îl poate închide (`ACHIEVED` / `ABANDONED`). Un obiectiv închis nu se mai modifică. Obiectivele nu se șterg (doar odată cu contul).

### progress_measurement
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| client_id | uuid FK | |
| measured_on | date | ziua măsurătorii (fără oră, ca `scheduled_date`); nu poate fi după ziua de azi a clientului |
| weight_kg | numeric(5,2), null | 20–400 |
| body_fat_pct | numeric(4,1), null | 2–70; necesar pentru formulele Katch-McArdle / Cunningham |
| fat_mass_kg | numeric(4,1), null | masa grasă în kg, 1–300 (decizia #43) |
| muscle_mass_pct | numeric(4,1), null | masa musculară în %, 10–90 (decizia #43) |
| muscle_mass_kg | numeric(4,1), null | masa musculară în kg, 5–250 (decizia #43) |
| waist_cm, hips_cm, chest_cm, arm_cm, thigh_cm | numeric(4,1), null | circumferințe în cm, 10–300 (decizia #41, în loc de `jsonb`) |
| notes | varchar(1000), null | |
| recorded_by | uuid, null FK → app_user | cine a înregistrat-o (clientul sau coach-ul); `null` dacă autorul și-a șters contul |
| created_at, updated_at | timestamptz | |

**Reguli (deciziile #41, #43):** cel puțin o valoare numerică (doar o notă nu ajunge). Valorile de compoziție corporală se introduc independent, așa cum le afișează aparatul (fără calcul din greutate și fără verificări între câmpuri). Clientul și coach-ul cu relație `ACTIVE` adaugă măsurători; doar autorul o modifică sau o șterge. Mai multe măsurători în aceeași zi sunt permise.

### progress_photo
**Neconstruit deocamdată:** pozele au fost scoase din slice-ul 2b (decizia #41). Pozele de progres sunt stocate în storage extern; în DB rămâne doar referința. Se șterg definitiv odată cu contul (vezi 8.2).
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| client_id | uuid FK → client_profile | |
| measurement_id | uuid, null FK → progress_measurement | |
| storage_key | varchar | cheia obiectului în storage |
| angle | varchar, null | `FRONT`, `SIDE`, `BACK` |
| taken_at | timestamptz | |

Vizibile doar clientului și coach-ului curent; accesul se face prin URL-uri semnate cu expirare scurtă, nu prin linkuri publice.

### nutrition_target  *(decizia #50)*
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| client_id | uuid FK → app_user, `ON DELETE CASCADE` | |
| valid_from | date | ziua de azi a clientului la salvare |
| valid_to | date, null | null = în vigoare; setat (ieri) când o țintă nouă o înlocuiește; `valid_to >= valid_from` |
| kcal | int | 800–6000 |
| protein_g, carbs_g, fat_g | numeric(5,1) | 0–1000 |
| origin | varchar | `CALCULATED`, `MANUAL_OVERRIDE` |
| set_by | uuid, null FK → app_user, `ON DELETE SET NULL` | coach-ul; null = contul lui a fost șters |
| created_at | timestamptz | |

Cel mult o țintă în vigoare per client (index unic parțial pe `client_id` unde `valid_to` e null) și o țintă per zi (UNIQUE `client_id, valid_from`).

### calculation
Trasabilitatea modului în care s-a obținut ținta. Cel mult una per țintă; o țintă introdusă manual nu are calcul.
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| nutrition_target_id | uuid UNIQUE FK → nutrition_target, `ON DELETE CASCADE` | |
| formula | varchar | `MIFFLIN_ST_JEOR`, `HARRIS_BENEDICT_ORIGINAL`, `HARRIS_BENEDICT_REVISED`, `KATCH_MCARDLE`, `CUNNINGHAM`, `SCHOFIELD`, `OXFORD` |
| inputs | jsonb | greutate (+ data), înălțime, vârstă, sex, activitate, % grăsime (+ data, null dacă nu e folosit), ajustare %, proteine g/kg, grăsimi g/kg |
| bmr, tdee | numeric(6,1) | |
| goal_adjustment_kcal | int | deficit/surplus |
| macro_split | jsonb | kcal, proteine, carbohidrați, grăsimi calculate (pot diferi de țintă dacă coach-ul le-a modificat) |
| calculated_at | timestamptz | |

**Reguli (decizia #50):** formula se alege per client (`client_profile.bmr_formula`). Greutatea și `body_fat_pct` vin din ultima `progress_measurement` care le are (până la ziua de azi a clientului). `KATCH_MCARDLE` și `CUNNINGHAM` cer `body_fat_pct`; dacă lipsește, API-ul întoarce 409 `BODY_FAT_REQUIRED`. Logica de calcul stă într-un serviciu dedicat, cu teste unitare pe fiecare formulă. Doar coach-ul cu relație `ACTIVE` calculează și salvează ținte; clientul și coach-ul (`ACTIVE` sau `PAUSED`) le văd.

---

## 4. Alimente și rețete

Ierarhie: `food` (generic) → `food_product` (produs de marcă) → `barcode`.

### food
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| name | varchar(120) | |
| kcal_100g | numeric(5,1) | 0–900 |
| protein_100g, carbs_100g, fat_100g | numeric(4,1) | 0–100 fiecare; suma ≤ 100 (CHECK) |
| fibre_100g | numeric(4,1), null | 0–100; lipsă = 0 în totaluri, afișat „–” (decizia #44) |
| portion_name | varchar(30), null | porția numită, ex. „baton”, „ou” (decizia #44) |
| portion_g | numeric(5,1), null | gramele porției, 1–2000; setat împreună cu `portion_name` (ambele sau niciunul, CHECK) |
| source | varchar | `SYSTEM`, `COACH`, `IMPORT`, `CLIENT` (`SYSTEM` = biblioteca de alimente, decizia #45; `IMPORT` vine cu codurile de bare) |
| owner_id | uuid, null FK → app_user `ON DELETE CASCADE` | null = global |
| deleted_at | timestamptz, null | doar alimentele coach-ului (ștergere soft); CHECK `source <> 'CLIENT' OR deleted_at IS NULL` |
| created_at, updated_at | timestamptz | |
| | | CHECK: `source IN ('SYSTEM','IMPORT')` ⇔ `owner_id IS NULL`; `COACH` / `CLIENT` ⇒ `owner_id IS NOT NULL` |

Fără `category` și fără `serving_g` (înlocuit de porția numită, decizia #44).

**Biblioteca de alimente (`source = SYSTEM`, decizia #45):** ~150 de alimente comune livrate printr-o migrare Flyway, numele și porția în engleză în `food`, traducerea în română în `food_translation`. Vizibile tuturor coach-ilor și clienților, doar pentru citire (nimeni nu le editează sau șterge); „Copiază în alimentele mele” creează un aliment propriu (`COACH` / `CLIENT`) cu numele în limba utilizatorului. Carbohidrații exclud fibrele (convenția etichetelor UE).

**Alimentele coach-ului (`source = COACH`):** coach-ul le creează, editează și șterge (soft: rămân în rețetele și planurile care le folosesc). Sunt vizibile clienților lui curenți (relație `ACTIVE` sau `PAUSED`), care le pot adăuga în planul lor.

**Produse private ale clientului (`source = CLIENT`, `owner_id` = clientul):**
- Clientul le adaugă manual (în #44 din planul lui alimentar; mai târziu și când scanarea nu găsește nimic).
- **Vizibilitate:** doar clientul proprietar și coach-ul lui **curent** (prin `coach_client` activ). La schimbarea coach-ului, accesul trece automat la noul coach.
- **Drepturi:** doar clientul le creează, editează și șterge. Coach-ul le vede și le poate folosi în planurile acelui client.
- **Utilizare permisă:** `food_diary_entry` din jurnalul acelui client și `meal_item` / `meal_item_ingredient` din planurile atribuite acelui client.
- **Utilizare interzisă:** `recipe_ingredient` (rețetele coach-ului sunt comune mai multor clienți), șabloane (`meal_plan.client_id IS NULL`), planurile altor clienți.
- **Ștergere:** definitivă, permisă doar dacă produsul nu e folosit în planuri; altfel API-ul întoarce 409 `FOOD_IN_USE`. Jurnalul nu blochează ștergerea: legătura devine null (decizia #51). La ștergerea contului se șterg definitiv toate (vezi 8.2).
- Regulile de mai sus se aplică în service și sunt acoperite de teste.
- Nu au traduceri (`food_translation` doar pentru conținutul global, vezi 8.1).

### food_product
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| food_id | uuid FK → food | |
| brand, product_name | varchar | |
| package_size_g | numeric, null | |
| external_source | varchar, null | ex. `OPEN_FOOD_FACTS` |
| external_id | varchar, null | |

### barcode
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| food_product_id | uuid FK | |
| owner_id | uuid, null FK → app_user | **denormalizat** din `food.owner_id` (necesar pentru indexurile parțiale); setat și ținut sincron de service, verificat prin teste |
| code | varchar | EAN-13 / UPC; **nu** e unic global (vezi indexurile) |
| format | varchar | `EAN13`, `EAN8`, `UPC_A` |
| | | `UNIQUE (code) WHERE owner_id IS NULL` – unic printre produsele globale (sistem și importate) |
| | | `UNIQUE (owner_id, code) WHERE owner_id IS NOT NULL` – unic per proprietar pentru produsele private |

Codul de bare este opțional pentru produsele clientului (ex. mâncare gătită acasă).

**Flux de scanare cod de bare:**
1. Clientul scanează codul → API caută întâi printre **produsele private ale clientului** (`barcode.owner_id` = clientul).
2. Dacă nu → caută printre **produsele globale** (`barcode.owner_id IS NULL`).
3. Dacă nu → interoghează sursa externă (ex. Open Food Facts; verifică licența și condițiile de utilizare), creează `food` + `food_product` + `barcode` globale cu `source = IMPORT`, apoi întoarce rezultatul. La import concurent al aceluiași cod, cererea care pierde primește conflict pe indexul unic și citește rândul deja creat.
4. Dacă nu există nici extern → clientul introduce manual produsul (`source = CLIENT`, privat; vezi mai sus).

*Notă:* scanarea cu camera funcționează bine pe aplicația mobilă; pe Flutter web camera e mai limitată, deci pe web se oferă introducere manuală a codului.

### recipe
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| owner_id | uuid FK → app_user `ON DELETE CASCADE` | coach-ul |
| title | varchar(120) | |
| language | varchar(2) | `ro` sau `en` (limba în care e scrisă rețeta); setată la creare din limba cererii, nu se editează (decizia #46) |
| description, instructions | text, null | |
| servings | smallint | 1–50 |
| prep_minutes, cook_minutes | smallint, null | 0–1440 |
| visibility | varchar | `PRIVATE`, `SHARED_WITH_CLIENTS` (vizibilă clienților curenți ai coach-ului) |
| kcal, protein_g, carbs_g, fat_g, fibre_g | numeric(9,1) | per porție, recalculat la salvarea rețetei și la modificarea unui aliment folosit |
| deleted_at | timestamptz, null | ștergere soft |
| created_at, updated_at | timestamptz | |

Doar coach-ii creează rețete (clienții nu, în #44). O rețetă are 1–50 ingrediente: alimentele proprii nesterse ale coach-ului și alimentele din bibliotecă (`SYSTEM`); niciodată alimente `CLIENT` sau ale altui coach. Un aliment al coach-ului șters după ce a fost pus într-o rețetă rămâne în ea (marcat „aliment șters”) și poate rămâne la salvările următoare, dar nu mai poate fi adăugat (decizia #46).

### recipe_ingredient
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| recipe_id | uuid FK | |
| food_id | uuid FK → food (`DEFERRABLE INITIALLY DEFERRED`, ca ștergerea contului să poată elimina rețetele și alimentele coach-ului) | alimentul propriu al coach-ului sau unul din bibliotecă (decizia #46) |
| quantity_g | numeric(6,1) | gramaj, 1–5000 |
| portion_count | numeric(4,2), null | numărul de porții, dacă s-a introdus în porții (0,25–50) |
| kcal, protein_g, carbs_g, fat_g, fibre_g | numeric(6,1) | valori pentru gramajul respectiv |
| position | smallint | |

---

## 5. Jurnal alimentar

Jurnalul **completează** planul (decizia #51): într-o zi cu plan, copia planului rămâne ce a mâncat clientul (#44), iar clientul bifează mesele mâncate (`meal.eaten_at`) și adaugă extra ce a mâncat în afara planului; într-o zi fără plan, clientul loghează liber pe tipuri de masă. Doar clientul scrie; coach-ul (`ACTIVE` sau `PAUSED`) citește.

### food_diary  *(unul per client per zi, creat la prima scriere)*
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| client_id | uuid FK → app_user `ON DELETE CASCADE` | |
| date | date | unique (client_id, date) |
| notes | varchar(1000), null | nota zilei |

### food_diary_entry  *(un extra din afara planului)*
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| diary_id | uuid FK `ON DELETE CASCADE` | |
| meal_type | varchar | `BREAKFAST`, `LUNCH`, `DINNER`, `SNACK` |
| position | smallint | ordinea în tipul de masă; maximum 60 de intrări pe zi |
| kind | varchar | `FOOD`, `RECIPE` |
| food_id | uuid, null FK → food `ON DELETE SET NULL` | setat la logare dacă `kind = FOOD` |
| recipe_id | uuid, null FK → recipe `ON DELETE SET NULL` | setat la logare dacă `kind = RECIPE` |
| name | varchar(120) | **snapshot** al numelui, în limba clientului |
| quantity_g | numeric(6,1), null | `FOOD`: 1–5000 |
| portion_count | numeric(4,2), null | `FOOD`: dacă s-a introdus în porții, 0,25–50 |
| servings | numeric(4,2), null | `RECIPE`: 0,25–20 |
| kcal, protein_g, carbs_g, fat_g, fibre_g | numeric(6,1) | **snapshot** la logare sau la schimbarea cantității |
| logged_at | timestamptz | |

**Reguli (decizia #51):** totalul „mâncat” al zilei = elementele nescoase ale meselor bifate (cu modificările clientului, urmând modificările ulterioare) + extra. Totalul „mâncat” numără mesele bifate din orice plan al clientului, inclusiv cel atribuit de un coach anterior, pentru oricine poate citi jurnalul; `mealDay`, `planned` și `mealsTickable` rămân limitate la planul vizibil apelantului. Ștergerea unui aliment sau a unei rețete nu e blocată de jurnal: legătura devine null, numele și valorile rămân.

---

## 6. Plan alimentar

Ierarhie: `meal_plan` → `meal_plan_day` → `meal` → `meal_item` → `meal_item_ingredient` (decizia #44).

Un **șablon** (`client_id IS NULL`) este un ciclu de `cycle_days` zile. La atribuire se face o **copie completă pe zile datate** (ca planurile de antrenament, #39): ziua `i` a copiei (data `start_date + i`) copiază ziua `i mod cycle_days` a șablonului. Modificările șablonului nu ajung la copii și invers.

### meal_plan
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| coach_id | uuid FK → app_user `ON DELETE CASCADE` | proprietarul |
| name | varchar(120) | |
| description | text, null | |
| cycle_days | smallint | lungimea ciclului șablonului, 1–14 (copia o păstrează pentru afișare) |
| client_id | uuid, null FK → app_user `ON DELETE CASCADE` | null = șablon |
| source_template_id | uuid, null FK → meal_plan `ON DELETE SET NULL` | doar copii |
| start_date | date, null | doar copii |
| length_days | smallint, null | doar copii, 1–90; sfârșitul se calculează: `start_date + length_days − 1` |
| status | varchar, null | `ACTIVE`, `ENDED`; doar copii |
| ended_at | timestamptz, null | setat dacă și numai dacă `status = ENDED` |
| created_at, updated_at | timestamptz | |

`client_id`, `start_date`, `length_days` și `status` sunt toate setate sau toate null (CHECK). Fără `is_template`, `end_date`, `DRAFT` / `COMPLETED` / `ARCHIVED`. Două planuri ale aceluiași client nu se suprapun (409 `MEAL_PLAN_OVERLAP`). `nutrition_target_id` se adaugă în slice-ul 7.

### meal_plan_day
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| meal_plan_id | uuid FK `ON DELETE CASCADE` | |
| day_index | smallint | de la 0; șablon `< cycle_days`, copie `< length_days`; UNIQUE (`meal_plan_id`, `day_index`) `DEFERRABLE` (ștergerea unei zile mută zilele următoare cu o poziție, decizia #47) |
| notes | text, null | |

### meal
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| meal_plan_day_id | uuid FK `ON DELETE CASCADE` | |
| meal_type | varchar | `BREAKFAST`, `LUNCH`, `DINNER`, `SNACK` |
| name | varchar(60), null | |
| time_of_day | time, null | |
| position | smallint | maximum 8 mese pe zi |
| eaten_at | timestamptz, null | doar în copia clientului: momentul în care clientul a bifat masa „Mâncat” (decizia #51); null = nebifată |

### meal_item  *(înlocuiește `meal_recipe`, decizia #44)*
O masă conține alimente simple și rețete, maximum 30 de elemente.
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| meal_id | uuid FK `ON DELETE CASCADE` | |
| kind | varchar | `FOOD`, `RECIPE` |
| position | smallint | |
| food_id | uuid, null FK → food (`DEFERRABLE INITIALLY DEFERRED`) | setat dacă și numai dacă `kind = FOOD` |
| quantity_g | numeric(6,1), null | `FOOD`: 1–5000 |
| portion_count | numeric(4,2), null | `FOOD`: dacă s-a introdus în porții, 0,25–50 |
| recipe_id | uuid, null FK → recipe (`DEFERRABLE INITIALLY DEFERRED`) | setat dacă și numai dacă `kind = RECIPE`; rețeta originală, **neschimbată** |
| servings | numeric(4,2), null | `RECIPE`: 0,25–20 |
| kcal, protein_g, carbs_g, fat_g, fibre_g | numeric(10,1) | valorile curente (`RECIPE`: suma ingredientelor nescoase) |
| original_quantity_g, original_portion_count, original_servings | numeric, null | valorile planificate; null = adăugat de client |
| added_by_client | boolean | |
| is_removed | boolean | scos de client (rămâne vizibil coach-ului) |
| modified_by | uuid, null FK → app_user `ON DELETE SET NULL` | |
| modified_at | timestamptz, null | |

### meal_item_ingredient  *(copia editabilă a ingredientelor, înlocuiește `meal_recipe_ingredient`)*
Când o rețetă intră într-o masă, ingredientele ei se **copiază** aici, scalate la `servings`. Clientul poate scoate, modifica gramajul sau adăuga ingrediente fără să afecteze rețeta originală.
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| meal_item_id | uuid FK `ON DELETE CASCADE` | elementul `RECIPE` |
| food_id | uuid FK → food (`DEFERRABLE INITIALLY DEFERRED`) | |
| source_recipe_ingredient_id | uuid, null FK `ON DELETE SET NULL` | informativ: o salvare a rețetei recreează ingredientele ei, deci legătura devine null; nimic nu depinde de ea |
| quantity_g | numeric(8,1) | gramaj curent (0–100000: ingredientul unei rețete scalat la porții) |
| portion_count | numeric(4,2), null | |
| original_quantity_g | numeric(8,1), null | gramajul planificat; null = adăugat de client |
| added_by_client | boolean | |
| is_removed | boolean | scos de client |
| kcal, protein_g, carbs_g, fat_g, fibre_g | numeric(8,1) | recalculat la fiecare modificare |
| modified_by | uuid, null FK → app_user `ON DELETE SET NULL` | |
| modified_at | timestamptz, null | |
| position | smallint | |

**Reguli (decizia #44):**
- Valorile nutritive sunt **snapshot** la adăugare sau la schimbarea cantității; modificarea ulterioară a unui aliment nu schimbă planurile.
- Totalurile (element, masă, zi) = suma rândurilor nescoase, calculate pe server.
- Modificările **clientului** schimbă doar valorile curente; `original_*` păstrează planul, deci diferența este exact ce a schimbat clientul. Modificările **coach-ului** într-o copie schimbă și valorile curente, și pe cele originale (sunt planul).
- Clientul scoate un element planificat cu `is_removed = true`; unul adăugat de el se șterge.
- **Ferestre de editare** (fusul clientului): clientul editează de ieri înainte, coach-ul de azi înainte; zilele mai vechi sunt doar pentru citire (409 `DAY_LOCKED`). Ultima modificare câștigă.
- Acces după #31 / #40: scrieri doar cu relație `ACTIVE`; `PAUSED` doar citire; coach-ul vede doar planurile pe care le deține.

**Șabloane (6a, decizia #47):** o masă dintr-un șablon conține alimentele proprii nesterse ale coach-ului, alimente din bibliotecă și rețetele proprii nesterse ale coach-ului (un aliment sau o rețetă ștearsă deja prezentă în zi poate rămâne). Un element `RECIPE` dintr-un șablon are doar număr de porții: ingredientele se copiază scalate și sunt doar pentru citire în șablon (modificarea lor vine cu copia clientului, 6b). Salvarea unei zile o înlocuiește complet și refotografiază toate elementele din alimentele și rețetele curente. Zilele ciclului se adaugă la sfârșit, se duplică la sfârșit sau se șterg (următoarele se mută cu o poziție; ultima zi rămasă nu se poate șterge). Cheile străine către `food` și `recipe` sunt `DEFERRABLE INITIALLY DEFERRED` (ștergerea contului coach-ului / clientului elimină în același timp planurile și alimentele); de aceea ștergerea definitivă a unui aliment al clientului verifică explicit în service dacă e folosit (409 `FOOD_IN_USE`).

**Vizibilitate coach:** modificările clientului sunt libere (fără aprobare), dar coach-ul le vede: API-ul expune valorile planificate și curente, elementele / ingredientele scoase și cele adăugate. Modificările de ingrediente făcute de client trimit coach-ului notificarea `RECIPE_CUSTOMIZED` (decizia #58); cele la nivel de element (porții, adăugarea sau scoaterea unui element întreg) nu notifică.

---

## 7. Antrenamente

Ierarhie: `workout_plan` → `workout` → `workout_exercise` → `workout_set`.

### exercise
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| name | varchar(120), not null | |
| primary_muscle_group | varchar(30), not null | CHECK în lista grupelor musculare (mai jos) |
| secondary_muscle_groups | varchar(30)[], not null, implicit `'{}'` | CHECK: toate valorile din lista grupelor musculare; nu poate conține `primary_muscle_group` |
| equipment | varchar(30), null | CHECK în lista echipamentelor (mai jos) |
| instructions | text, not null, implicit `''` | text simplu, cu liniile noi păstrate |
| video_url | varchar(500), null | neutilizat până la slice-ul de media (decizia #33) |
| owner_id | uuid, null FK → app_user, `ON DELETE CASCADE` | null = global |
| created_at, updated_at | timestamptz, not null | |
| deleted_at | timestamptz, null | soft delete; se șterg doar exercițiile proprii |

**Grupe musculare (15):** `CHEST`, `BACK`, `SHOULDERS`, `BICEPS`, `TRICEPS`, `FOREARMS`, `ABS`, `OBLIQUES`, `GLUTES`, `QUADRICEPS`, `HAMSTRINGS`, `CALVES`, `ADDUCTORS`, `ABDUCTORS`, `FULL_BODY`.

**Echipament (10):** `BARBELL`, `DUMBBELL`, `KETTLEBELL`, `MACHINE`, `CABLE`, `BODYWEIGHT`, `BAND`, `SMITH_MACHINE`, `EZ_BAR`, `OTHER`.

Ambele liste sunt fixe (varchar + CHECK); adăugarea unei valori = migrare care înlocuiește CHECK-ul, plus cheie nouă în `.arb` și valoare nouă în enum-ul Java. Regulă: `secondary_muscle_groups` nu conține `primary_muscle_group`. Fără unicitate pe `name` (un coach poate avea „Squat” și „Squat (copy)”). Indexuri: `(owner_id) WHERE deleted_at IS NULL`; `(lower(name))`.

Exercițiile se șterg doar *soft* (`deleted_at`), ca istoricul antrenamentelor să rămână intact.

`ON DELETE CASCADE` pe `owner_id`. Din 3b-1, `workout_exercise.exercise_id` referă exerciții (FK `NO ACTION`, `DEFERRABLE INITIALLY DEFERRED`): ștergerea unui coach șterge în cascadă și exercițiile, și antrenamentele lui din bibliotecă, iar verificarea se face la commit, după toate cascadele. Când planurile clienților (3b-3) vor referi exercițiile coach-ului, ștergerea contului de coach (§10 #2) trebuie rezolvată.

### workout_plan
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| coach_id | uuid FK → app_user, `ON DELETE CASCADE` | proprietarul |
| name | varchar(120), not null | |
| description | text, null | |
| weeks | smallint, not null, implicit 1 | 1–52 (CHECK); numărul de săptămâni din grilă, inclusiv cele goale |
| created_at, updated_at | timestamptz, not null | `updated_at` se actualizează la orice modificare a planului sau a antrenamentelor lui |
| client_id | uuid, null FK → app_user, `ON DELETE CASCADE` | null = șablon; setat = plan al clientului (3b-3) |
| source_template_id | uuid, null FK → workout_plan, `ON DELETE SET NULL` | șablonul din care s-a copiat; doar la planurile clienților (CHECK) |
| start_date | date, null | începutul planului clientului, mereu o zi de luni (CHECK) |
| status | varchar, null | `ACTIVE`, `ENDED`; doar la planurile clienților |
| ended_at | timestamptz, null | setat dacă și numai dacă `status = ENDED` (CHECK) |

`client_id`, `start_date` și `status` sunt toate setate sau toate null (CHECK). Nu există `is_template` (șablon = `client_id IS NULL`) și nici `end_date` (se calculează: `start_date + weeks × 7 − 1`). Faza afișată (urmează / în curs / încheiat) se calculează din date, nu se stochează (decizia #39).

**Grila (3b-2, decizia #38):** planul este o grilă săptămâni × zile (luni–duminică). Fiecare antrenament din plan are `day_index` = (săptămâna − 1) × 7 + ziua (0 = luni din săptămâna 1), cu `0 ≤ day_index < weeks × 7`; maximum 5 antrenamente pe zi, ordonate după `created_at`. Coach-ul adaugă într-o zi o **copie** a unui antrenament din bibliotecă și o poate edita separat; mută antrenamente între zile, adaugă, duplică (la final) și șterge săptămâni (săptămânile următoare se mută cu 7 zile mai devreme).

**Flux (3b-3, decizia #39):** coach-ul creează un șablon → „Atribuie clientului" (client cu relație `ACTIVE` + o zi de luni) face o **copie profundă** (plan, antrenamente, exerciții, seturi) cu `client_id`, `source_template_id`, `start_date` și `status = ACTIVE`; fiecare antrenament primește `client_id` și `scheduled_date = start_date + day_index`, cu `status = PLANNED`, și apare în calendar → coach-ul editează copia pentru clientul respectiv, cu datele ținute sincron. Editarea copiei nu afectează șablonul, iar editarea șablonului nu afectează copiile. Doar antrenamentele `PLANNED` se pot modifica; „Schimbă începutul" și ștergerea planului sunt permise doar cât timp toate antrenamentele sunt `PLANNED`; „Încheie planul" șterge antrenamentele `PLANNED` de azi înainte (fusul orar al clientului) și face planul doar pentru citire.

### workout
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| workout_plan_id | uuid, null FK → workout_plan, `ON DELETE CASCADE` | setat = antrenament din plan (3b-2); null = bibliotecă sau programare; în planul unui client are și `client_id` + `scheduled_date` (3b-3) |
| coach_id | uuid, null FK → app_user | proprietarul unui antrenament din bibliotecă; la o programare, coach-ul care a programat-o |
| client_id | uuid, null FK → app_user | setat = programare pentru acel client (3b-cal); `ON DELETE CASCADE` |
| name | varchar(120) | |
| description | text, null | |
| day_index | int, null | ziua din grila planului (0 = luni, săptămâna 1); setat dacă și numai dacă `workout_plan_id` e setat (CHECK), 0–363 |
| scheduled_date | date, null | ziua programată; setat dacă și numai dacă `client_id` e setat (CHECK) |
| start_time | time, null | ora de început, ora locală a clientului (fără fus orar); doar la programări (3b-cal-2, decizia #37) |
| duration_minutes | smallint, null | 5–600; setat dacă și numai dacă `start_time` e setat (CHECK); antrenamentul se termină până la 24:00 |
| status | varchar | `PLANNED`, `IN_PROGRESS`, `COMPLETED`, `SKIPPED` |
| started_at, completed_at | timestamptz, null | |
| client_notes | text, null | |
| perceived_exertion | smallint, null | RPE 1–10 |

**Trei tipuri de antrenament (decizia #35, extinsă de #36):** **bibliotecă** (`coach_id` setat, fără client, fără plan), **programare** (`coach_id` + `client_id` + `scheduled_date`, fără plan; 3b-cal) și **antrenament din plan** (`workout_plan_id` setat; 3b-2). În 3b-2 un antrenament din plan nu putea fi și programare (CHECK `workout_plan_id IS NULL OR client_id IS NULL`); 3b-3 elimină acest CHECK: antrenamentele din planul unui client sunt datate (`client_id` + `scheduled_date = start_date + day_index`, garantat de serviciu) și apar în calendar ca programările (decizia #39). Endpointurile bibliotecii nu văd copiile din planuri. Programările și planurile conțin **copii** ale antrenamentelor din bibliotecă, nu legături, deci antrenamentele din bibliotecă se șterg definitiv. `client_id`, `scheduled_date` și `status` se creează în 3b-cal; `workout_plan_id` și `day_index` în 3b-2; celelalte câmpuri de execuție (`started_at`, `completed_at`, `client_notes`, `perceived_exertion`, valorile `actual_*`) în migrările slice-urilor care le folosesc (3c). Calendarul coach-ului citește datele direct din `workout.scheduled_date`.

### workout_exercise
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| workout_id | uuid FK | |
| exercise_id | uuid FK | |
| position | int | |
| superset_group | int, null | |
| rest_seconds | int, null | |
| coach_notes | text, null | |

### workout_set
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| workout_exercise_id | uuid FK | |
| set_number | int | |
| set_type | varchar | `WARMUP`, `WORKING`, `DROP`, `FAILURE` |
| planned_reps | int | obligatoriu, 1–100 |
| planned_weight_kg, planned_rpe | numeric, numeric, null | kg 0–1000; RPE 1–10 în pași de 0,5 |
| actual_reps, actual_weight_kg, actual_rpe | int, numeric, numeric, null | completate de client |
| completed_at | timestamptz, null | |

### 7.1 Regula de imutabilitate
- Un `workout` cu `status = COMPLETED` sau `SKIPPED` (împreună cu `workout_exercise` și `workout_set` aferente) **nu mai poate fi modificat** de coach sau client (excepție: clientul poate adăuga o singură dată evaluarea cu stele unui antrenament `COMPLETED`, în `feedback`). Se impune în service layer și se acoperă cu teste.
- Coach-ul modifică, mută și șterge doar antrenamente `PLANNED` (programări și antrenamente din plan); din `IN_PROGRESS` antrenamentul îi aparține clientului (decizia #40).
- Editările unui plan activ se aplică doar antrenamentelor `PLANNED` / viitoare.
- Astfel istoricul rămâne fidel pentru calculul progresului.

---

## 8. Interacțiune și transversale

### task  *(sarcină unică dată de coach clientului)*
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| client_id | uuid FK → app_user, `ON DELETE CASCADE` | |
| coach_id | uuid FK → app_user, `ON DELETE CASCADE` | autorul |
| title | varchar(200) | obligatoriu; CHECK 1–200 de caractere |
| description | text, null | CHECK null sau 1–2000 de caractere |
| due_date | date, null | ziua limită, fără fus orar (#37) |
| status | varchar(16) | `OPEN`, `DONE`, `CANCELLED` (CHECK) |
| completed_at | timestamptz, null | setat doar în `DONE` (CHECK) |
| created_at, updated_at | timestamptz | |
| | | index (client_id, status, due_date); (coach_id) pentru cascadă |

„Întârziată” nu se stochează: `OPEN` cu `due_date` înaintea zilei de azi a clientului (`ClientToday`). Nu există ștergere, doar anulare. Când relația coach–client devine `ENDED`, sarcinile `OPEN` ale acelui coach pentru client devin `CANCELLED` în aceeași tranzacție (decizia #59).

### feedback  *(doar clientul evaluează antrenamentul, cu stele)*
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| workout_id | uuid FK → workout, **unique** | un singur feedback per antrenament |
| client_id, coach_id | uuid FK → app_user | |
| rating | smallint | `CHECK (rating BETWEEN 1 AND 5)` |
| comment | text, null | opțional |
| created_at | timestamptz | |

Se poate crea doar după ce antrenamentul este `COMPLETED`: la finalizare sau ulterior, o singură dată (decizia #40). În 3c `comment` nu se folosește: comentariul clientului de la finalizare se salvează în `workout.client_notes`.

### message  *(mesagerie client–coach)*
Mesajele aparțin relației `coach_client`; dacă relația se încheie și clientul își schimbă coach-ul, noua relație începe o conversație nouă.

**Timp real:** livrare prin WebSocket (Spring WebSocket + STOMP). Autentificarea JWT se verifică la handshake, iar la fiecare abonare/trimitere se verifică că utilizatorul face parte din `coach_client`-ul respectiv. Mesajele se salvează întotdeauna în DB înainte de livrare; un utilizator offline le primește la reconectare. Mesajele nu scriu rânduri în `notification`: chatul are propriul badge de necitite (decizia #58).
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| coach_client_id | uuid FK → coach_client | |
| sender_id | uuid FK → app_user | |
| body | text | |
| sent_at | timestamptz | |
| read_at | timestamptz, null | când celălalt a deschis conversația; null = necitit |

`CHECK ck_message_body (char_length(body) BETWEEN 1 AND 2000)`. Indexuri: `ix_message_conversation_sent (coach_client_id, sent_at DESC, id DESC)` pentru istoric și ultimul mesaj; parțial `ix_message_unread (coach_client_id, sender_id) WHERE read_at IS NULL` pentru numărătoare. Cheile externe `coach_client_id` și `sender_id` au `ON DELETE CASCADE`. Mesajele nu se modifică și nu se șterg (doar `read_at` se setează o dată); dispar odată cu contul clientului (8.2). Decizia #56.

### calendar_event
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| coach_id | uuid FK → app_user | |
| client_id | uuid, null FK → app_user | null = eveniment personal / blocare program |
| type | varchar | `APPOINTMENT`, `BLOCKED`, `REMINDER` (antrenamentele nu sunt evenimente: calendarul le citește din `workout.scheduled_date`, decizia #36) |
| title | varchar | |
| start_at, end_at | timestamptz | |
| all_day | boolean | |
| recurrence_rule | varchar, null | RRULE |

### appointment  *(1–1 cu calendar_event de tip APPOINTMENT)*
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| calendar_event_id | uuid FK, unique | |
| status | varchar | `REQUESTED`, `CONFIRMED`, `CANCELLED`, `COMPLETED`, `NO_SHOW` |
| mode | varchar | `IN_PERSON`, `ONLINE` |
| location_or_link | varchar, null | |
| cancelled_by | uuid, null FK | |
| cancel_reason | text, null | |

### reschedule_request
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| appointment_id | uuid FK | |
| requested_by | uuid FK → app_user | |
| proposed_start_at, proposed_end_at | timestamptz | |
| reason | text, null | |
| status | varchar | `PENDING`, `ACCEPTED`, `REJECTED`, `EXPIRED` |
| responded_at | timestamptz, null | |

### weekly_review  *(review-ul săptămânal al coach-ului)*
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| client_id | uuid FK → app_user (`ON DELETE CASCADE`) | se șterge odată cu contul clientului (8.2) |
| coach_id | uuid FK → app_user (`ON DELETE CASCADE`, ca toate coloanele `coach_id`) | autorul; ștergerea contului de coach nu există încă |
| week_start | date | luni (CHECK `extract(isodow from week_start) = 1`); săptămâna luni–duminică după data clientului |
| rating | smallint | 1–5 (CHECK) |
| message | text | tăiat de spații la capete, 1–2000 de caractere (CHECK pe `char_length`) |
| created_at, updated_at | timestamptz | |
| | | UNIQUE (client_id, coach_id, week_start); index (client_id, week_start DESC) |

Un review pe (client, coach, săptămână). Doar coach-ul `ACTIVE` al clientului scrie, doar propriile review-uri; clientul și noul coach le citesc pe toate (decizia #54). Nu se auditează. Decizia #13 (`feedback`: clientul evaluează antrenamentul) rămâne neschimbată.

### nutrition_day_review  *(feedback-ul zilnic al coach-ului pe alimentație)*
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| client_id | uuid FK → app_user (`ON DELETE CASCADE`) | se șterge odată cu contul clientului (8.2) |
| coach_id | uuid FK → app_user (`ON DELETE CASCADE`, ca toate coloanele `coach_id`) | autorul |
| day | date | ziua evaluată, după data clientului (`ClientToday`) |
| verdict | varchar(16) | `ON_TRACK`, `PARTLY`, `OFF_TRACK` (CHECK) |
| message | text, null | tăiat de spații la capete; gol după tăiere = null; 1–2000 de caractere (CHECK pe `char_length`) |
| created_at, updated_at | timestamptz | |
| | | UNIQUE (client_id, coach_id, day); index (client_id, day) |

Un feedback pe (client, coach, zi); `PUT` creează sau înlocuiește. Doar coach-ul `ACTIVE` al clientului scrie, doar propriul feedback; clientul și noul coach îl citesc pe tot (decizia #55). Nu se auditează.

### notification  *(notificare în aplicație)*
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK → app_user, `ON DELETE CASCADE` | destinatarul |
| related_user_id | uuid FK → app_user, `ON DELETE CASCADE` | cealaltă parte: clientul pentru coach, coach-ul pentru client |
| type | varchar(32) | `WORKOUT_COMPLETED`, `WORKOUT_SKIPPED`, `RECIPE_CUSTOMIZED`, `WORKOUT_ASSIGNED`, `MEAL_PLAN_ASSIGNED`, `WEEKLY_REVIEW_POSTED`, `NUTRITION_DAY_REVIEWED`, `TASK_ASSIGNED`, `TASK_COMPLETED` (CHECK) |
| payload | jsonb | datele din care aplicația compune textul; câmpurile depind de `type` |
| channel | varchar(16) | implicit `IN_APP`; CHECK permite doar `IN_APP` |
| group_key | varchar(128), null | doar la tipurile grupate, ex. `RECIPE_CUSTOMIZED:<clientId>:2026-12-22` |
| created_at | timestamptz | |
| read_at | timestamptz, null | |
| | | UNIQUE (user_id, group_key); index (user_id, created_at DESC); parțial (user_id) WHERE read_at IS NULL; (created_at) pentru curățare; (related_user_id) pentru cascadă |

`sent_at` nu există până când nu apare un canal de email sau push. Rândurile se șterg după 90 de zile (decizia #58). `payload`:

| `type` | `payload` |
|---|---|
| `WORKOUT_COMPLETED` | `workoutId`, `workoutName`, `stars` (null dacă nu s-a dat) |
| `WORKOUT_SKIPPED` | `workoutId`, `workoutName` |
| `RECIPE_CUSTOMIZED` | `date` (ziua mesei) |
| `WORKOUT_ASSIGNED` | `kind` (`PLAN` / `BOOKING`); PLAN: `planId`, `planName`, `startDate`; BOOKING: `workoutId`, `workoutName`, `date` |
| `MEAL_PLAN_ASSIGNED` | `planId`, `planName`, `startDate` |
| `WEEKLY_REVIEW_POSTED` | `reviewId`, `weekStart` |
| `NUTRITION_DAY_REVIEWED` | `date` |
| `TASK_ASSIGNED` | `taskId`, `title`, `dueDate` (opțional) |
| `TASK_COMPLETED` | `taskId`, `title` (ale ultimei bifări) |

### app_setting  *(setări ale platformei, decizia #61)*
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| setting_key | varchar(64), unique | `COACH_SIGNUP_ENABLED` (CHECK) |
| value | varchar(200) | `true` / `false` pentru această cheie (CHECK) |
| updated_by | uuid, null FK → app_user (`ON DELETE SET NULL`) | admin-ul care a schimbat-o ultimul |
| created_at, updated_at | timestamptz | |

Un rând lipsă înseamnă că se aplică valoarea din mediu (`COACH_SIGNUP_ENABLED`); după prima schimbare din zona de administrare contează doar rândul.

### audit_log  *(append-only)*
| Câmp | Tip | Note |
|---|---|---|
| id | uuid PK | |
| actor_user_id | uuid, null FK → app_user (`ON DELETE SET NULL`) | cine a făcut acțiunea; null = sistem sau login eșuat |
| action | varchar | `CREATE`, `UPDATE`, `DELETE`, `LOGIN`, `LOGIN_FAILED`, `ACCESS_MEDICAL_INFO` (CHECK); `EXPORT` se adaugă când există exportul |
| entity_type, entity_id | varchar, uuid null | numele tabelei: `app_user`, `client_profile`, `medical_info`, `goal`, `progress_measurement`, `coach_client`, `app_setting` (CHECK); `entity_id` null când nu e un singur rând |
| subject_user_id | uuid, null FK → app_user (`ON DELETE SET NULL`) | al cui date sunt atinse (clientul; contul însuși la login / parolă și la acțiunile admin-ului); null la `app_setting` |
| ip_address | inet, null | |
| details | jsonb, null | doar numele câmpurilor modificate, coduri de stare și motive; **niciodată valori** |
| occurred_at | timestamptz | |

Scris doar de backend, fără API (decizia #42).

---

## 8.1 Traduceri (română / engleză)

- **Interfața:** fișiere de localizare în Flutter (`ro`, `en`).
- **Conținut de sistem** (alimente și exerciții globale, cu `owner_id` null): traduceri în tabele separate; câmpurile din tabela de bază conțin limba implicită.
- **Conținut creat de utilizatori** (rețete, planuri, mesaje): într-o singură limbă, fără traducere automată; rețetele au câmpul `language`.
- **Alimente importate extern:** păstrează numele din sursă; dacă nu există traducere în limba utilizatorului, se afișează numele original.

### food_translation
| Câmp | Tip | Note |
|---|---|---|
| food_id | uuid FK → food | |
| locale | varchar | `ro`, `en` |
| name | varchar(120) | |
| portion_name | varchar(30), null | traducerea porției; setată exact când alimentul are porție (decizia #45) |
| | | PK (food_id, locale); FK `ON DELETE CASCADE`; creată în decizia #45 (doar rânduri `ro`, engleza e în `food`) |

### exercise_translation  *(amânat)*
Tabelul **nu este creat** în slice-ul 3a (decizia #33): exercițiile globale sunt doar în engleză până se adaugă traducerile, ca o schimbare separată.

| Câmp | Tip | Note |
|---|---|---|
| exercise_id | uuid FK → exercise | |
| locale | varchar | `ro`, `en` |
| name | varchar | |
| instructions | text | |
| | | PK (exercise_id, locale) |

---

## 8.2 Ștergerea contului

**Regula:** când un client își șterge contul, **toate datele lui se șterg definitiv** (fără soft delete), imediat, fără perioadă de grație și fără anulare. Imutabilitatea (7.1) nu blochează ștergerea: antrenamentele `COMPLETED`, `SKIPPED` și `IN_PROGRESS` se șterg și ele. Decizia #57.

Flux:
1. Doar un `client` își poate șterge singur contul (`DELETE /me`); pentru `coach` și ADMIN răspunsul e 403 `ACCOUNT_DELETION_NOT_ALLOWED` (ștergerea contului de coach: întrebarea deschisă #2). ADMIN poate șterge contul unui client din zona de administrare (decizia #62), cu aceiași pași. Clientul confirmă cu parola (și, în aplicație, cu o bifă „am înțeles că nu poate fi anulat”). O parolă greșită dă 400 `INVALID_CURRENT_PASSWORD` și consumă din limita de login (5 per email în 15 minute; peste ea, 429).
2. Într-o singură tranzacție (`AccountDeletionService`):
   - se șterg rândurile `coach_invite` folosite de client (`used_by_client_id`; conțin numele și emailul lui așa cum le-a scris coach-ul). Invitațiile neacceptate către același email nu sunt legate de cont și rămân;
   - se anonimizează `audit_log` (pasul 4);
   - se șterge `app_user`. Tot restul se șterge prin `ON DELETE CASCADE`: `refresh_token`, `user_action_token`, `client_profile`, `medical_info`, `goal`, `progress_measurement`, `nutrition_target` + `calculation`, `food_diary` + intrări, produsele lui private (`food` cu `source = CLIENT`), planurile atribuite lui (`meal_plan`, `workout_plan` cu tot ce conțin, inclusiv `meal_item` și `meal_item_ingredient`), programările și antrenamentele lui cu `feedback`, `task`, `weekly_review`, `nutrition_day_review`, `coach_client`, `message`, `user_consent` și `notification` (cele primite de el și cele primite de coach despre el, prin `user_id` / `related_user_id`). Coloanele de autor care trimit spre `app_user` au `ON DELETE SET NULL`.
   - Regula pentru slice-urile viitoare (`progress_photo`, `food_product`, `barcode`, `calendar_event` / `appointment` / `reschedule_request`): orice FK spre `app_user`, direct sau printr-o tabelă care se șterge în cascadă de la `app_user`, e `ON DELETE CASCADE` sau `SET NULL`. Testul `UserForeignKeyGuardTest` o verifică; singurele excepții permise sunt referințele amânate (deferred) spre `food`, `recipe` și `exercise`, fiecare cu motiv în lista de excepții a testului.
3. Fișierele din storage (pozele de progres) se șterg printr-un job asincron, cu reîncercare dacă eșuează. Până se confirmă ștergerea, cheia rămâne într-o tabelă de ștergeri în așteptare, fără alte date personale. *Se construiește odată cu slice-ul de poze.*
4. `audit_log`: rândurile unde utilizatorul este actor sau subiect se **păstrează anonimizate**: în aceeași tranzacție, înainte de ștergerea lui `app_user`, se golește `ip_address` și se pune `entity_id` = null acolo unde e id-ul clientului (`entity_id` nu are cheie externă, deci cascada nu îl atinge); cheile externe `ON DELETE SET NULL` golesc apoi `actor_user_id` / `subject_user_id`. `details` nu conține date personale (decizia #42). Ștergerea făcută de client nu scrie un rând de audit; cea făcută de ADMIN scrie unul care nu îl identifică pe client (#62).
5. După commit:
   - clientul primește un email de confirmare (doar prenumele, fără link și fără alte date);
   - tokenurile de acces deja emise sunt respinse până expiră (15 minute): id-ul rămâne într-un registru în memorie (`DeletedUsers`), verificat la decodarea JWT (REST 401, `CONNECT` STOMP refuzat). La fel ca rate limiter-ul (întrebarea #7), registrul presupune o singură instanță; după un restart în acest interval tokenul vechi mai merge până expiră, dar scrierile eșuează pe cheile externe și citirile sunt goale (acceptat);
   - sesiunile STOMP deschise ale clientului se închid cu `ERROR` „Account deleted”;
   - în aplicație clientul e delogat local și vede un mesaj pe pagina de login.
6. Coach-ul nu este notificat. Clientul și mesajele din conversație dispar de la orice coach; coach-ul curent (dacă există) primește doar evenimentul live `CONVERSATION_DELETED` pe `/user/queue/chat`, iar aplicația scoate conversația din pagina de mesaje.

Notă: copiile din backup-uri dispar abia la rotația backup-urilor; politica de retenție a backup-urilor trebuie definită și comunicată în politica de confidențialitate.

---

## 9. Decizii luate

| # | Subiect | Decizie |
|---|---|---|
| 1 | Coach-i per client | Unul singur |
| 2 | Cont dual | Nu; un singur rol per utilizator |
| 3 | Organizații | Nu |
| 4 | Șabloane | Da: șablon → copie per client → editare |
| 5 | Planuri finalizate | Imutabile |
| 6 | Rețete în plan | Copie editabilă a ingredientelor; clientul poate scoate/modifica/adăuga |
| 7 | Surse alimente | Manual + import extern; scanare cod de bare |
| 8 | Nutrienți | Macro + fibre (modificat prin #44) |
| 9 | Formule BMR | Toate, selectabile per client |
| 10 | Acces `medical_info` | Doar client + coach curent; câmp general (accidentări) |
| 11–12 | GDPR / criptare câmpuri | Decizie luată; vezi nota de mai jos |
| 13 | Feedback | Doar client → antrenament, 1–5 stele |
| 14 | Mesagerie | Da, client ↔ coach |
| 15 | Plăți | Nu |
| 17 | Offline | Nu |
| 18 | Storage fișiere | Doar poze de progres |
| 19 | Rol ADMIN | Da |
| 20 | Mesagerie | WebSocket, timp real |
| 21 | Modificări rețete de client | Coach-ul le vede, fără aprobare |
| 22 | Schimbare coach | Fără opțiune dedicată; regula implicită în 10.1 |
| 23 | Limbi | Română și engleză |
| 24 | Ștergere cont client | Ștergere completă și definitivă (8.2) |
| 25 | Produse adăugate de client | `food` privat (`source = CLIENT`, `owner_id` = client), vizibil doar clientului și coach-ului curent, folosit doar în jurnalul și planurile acelui client; cod de bare unic global printre produsele globale și unic per proprietar printre cele private (indexuri parțiale); căutare: client → global → Open Food Facts (§4) |
| 26 | Invitații coach–client | Cod personal, de unică folosință, cu etichetă opțională, expirare 7 zile, revocabil, afișat o singură dată; clientul se înregistrează cu codul și se creează `coach_client` `ACTIVE`; `INVITED` eliminat din `coach_client.status`; un client fără coach se poate lega cu un cod nou (§2) |
| 27 | Spring Boot 4 | Se păstrează Spring Boot 4.1.1 (Jackson 3, Spring Security 7, springdoc 3.x) |
| 28 | Sesiuni | JWT de acces propriu (15 min, HS256) + refresh token opac rotativ (30 zile) cu detectarea reutilizării; același API pentru web și mobil |
| 29 | Verificare email și resetare parolă | Incluse; emailuri text simplu din `MessageSource` (ro/en); Mailpit local, SMTP prin configurare în producție; coach-ul `PENDING` nu poate crea invitații, clientul `PENDING` nu are restricții |
| 30 | Înregistrare coach deschisă | Oricine se poate înregistra ca coach; devine `ACTIVE` după verificarea emailului; primul ADMIN se creează la pornire din `ADMIN_EMAIL` / `ADMIN_PASSWORD` |
| 31 | `PAUSED` și încheierea relației | `PAUSED` = încă coach curent, coach-ul are acces doar pentru citire, chatul rămâne deschis; coach-ul sau clientul poate încheia relația, doar coach-ul poate pune în pauză / relua (§2) |
| 32 | Lista de clienți a coach-ului | „Adaugă client" = invitație cu nume (`label`) + email (coloană nouă în `coach_invite`); `INVITED` nu revine în `coach_client`, ci se derivă din invitațiile `PENDING` (inclusiv expirate, marcate ca atare). Lista: paginată, căutare după nume/email (fără diferență de majuscule), filtru `INVITED` / `ACTIVE` / `PAUSED` / `ENDED`; implicit fără `ENDED`; `ENDED` doar la filtrare explicită, doar nume și date, un rând per client; emailul nu apare și nu se poate căuta după el (schimbat odată cu #65: adresa actuală a unui fost client nu îl mai privește pe fostul coach). Invitațiile se pot regenera (cod nou, același rând) sau anula. Fără email automat (§2) |
| 33 | Biblioteca de exerciții (slice 3a) | Seed de 100 de exerciții globale în engleză, scrise pentru proiect (migrare Flyway). `exercise_translation` nu se creează acum (§8.1); traducerile vin ulterior. Grupele musculare și echipamentul sunt liste fixe (varchar + CHECK), etichetele sunt în `.arb`, API-ul poartă doar coduri. Coach-ul creează, editează, duplică și șterge (soft) doar exercițiile proprii; cele globale sunt doar pentru citire, „Duplică” copiază un exercițiu global sau propriu în cele proprii; clienții nu răsfoiesc biblioteca. `video_url` rămâne coloană neutilizată; încărcarea și playerul vin într-un slice ulterior de media |
| 34 | Profil client, note de sănătate, obiective | Clientul completează profilul după înregistrare; coach-ul cu relație `ACTIVE` îl poate completa sau edita; `bmr_formula` o schimbă doar coach-ul. Notele de sănătate (`medical_info`) și obiectivele au autor (`created_by` / `set_by`); doar autorul editează, oricare parte închide un obiectiv sau schimbă `active` la o notă; fără ștergere. `client_id` → `app_user` (pot exista înaintea profilului). Coach-ul `PAUSED` doar citește. Schimbarea de coach: noul coach vede tot istoricul (§10 #1) (§3) |
| 35 | Biblioteca de antrenamente (slice 3b-1) | Șabloane pe două niveluri: antrenamente reutilizabile ale coach-ului, apoi planuri care le aranjează (3b-2) și conțin copii ale lor. 3b se împarte în 3b-1 (antrenamente), 3b-2 (planuri), 3b-3 (atribuire la client și editarea copiei). Doar antrenamente cu exerciții (fără video, fără formate, fără etichete); un rând per set (tip, repetări obligatorii, kg, RPE); superseturi = exerciții consecutive cu același `superset_group`. Salvarea trimite tot antrenamentul și îi înlocuiește conținutul; doar coach-ul proprietar îl vede și îl modifică. Exercițiile proprii șterse (soft) rămân în antrenamentele care le folosesc |
| 36 | Calendarul de antrenamente (slice 3b-cal) | Fila „Calendar” în secțiunea Antrenamente. Coach-ul programează un antrenament din bibliotecă pentru un client într-o zi (fără oră); programarea este o copie profundă (`workout` cu `client_id` + `scheduled_date`, `status = PLANNED`), editabilă, mutabilă pe altă zi și ștearsă de coach; `COMPLETED` nu se mai modifică (7.1). Vizualizare săptămână (implicit) și lună, toți clienții cu filtru per client; săptămâna începe luni. Acces după #31: `ACTIVE` citește și scrie, `PAUSED` doar citește, `ENDED` nu vede. Calendarul citește `workout.scheduled_date`; `calendar_event` pierde tipul `WORKOUT`. Clientul își vede antrenamentele în 3c |
| 37 | Ora antrenamentelor programate (slice 3b-cal-2) | O programare poate avea opțional ora de început și durata (ambele sau niciuna; implicit „oricând în ziua respectivă”). Ora este ora locală a clientului (wall-clock), stocată ca `time` fără fus orar, ca și `scheduled_date`; regula „timestamp-uri `timestamptz` în UTC” se aplică momentelor în care se întâmplă ceva (`created_at`, `completed_at`). Durata 5–600 min, fără trecere peste miezul nopții; suprapunerile sunt permise. Săptămâna devine grilă pe ore (care se deschide la 06:00, derulare 00–24), luna afișează ora pe etichete; ora se setează din dialogul de programare și din antet, fără drag & drop. Ședințele cu coach-ul rămân programări (`appointment`, slice 8) și vor folosi aceeași grilă. Înlocuiește regula „doar ziua” din #36 |
| 38 | Planurile de antrenament (slice 3b-2) | Fila „Planuri” în secțiunea Antrenamente. Un plan (nume, descriere opțională, 1–52 săptămâni) este o grilă săptămâni × zile; o zi are 0–5 antrenamente, stocate ca `workout` cu `workout_plan_id` + `day_index`. Adăugarea într-o zi copiază un antrenament din bibliotecă; copia se editează cu același editor, fără să schimbe biblioteca. Mutare prin „Mută în…” (fără drag & drop); săptămâni: adaugă, duplică (la final), șterge (următoarele se mută). Fiecare acțiune se salvează imediat. Planul poate fi duplicat și șters (definitiv, cu copiile lui). În 3b-2 planurile sunt doar șabloane; `client_id`, `is_template`, `source_template_id`, `status` și datele vin în 3b-3 |
| 39 | Planurile clienților (slice 3b-3) | „Atribuie clientului" (doar pe șabloane, client `ACTIVE`, început într-o zi de luni) face o copie profundă datată: `workout_plan` cu `client_id`, `source_template_id`, `start_date`, `status = ACTIVE`; antrenamentele primesc `client_id` + `scheduled_date = start_date + day_index`, `PLANNED`. Șablon = `client_id IS NULL` (fără `is_template`); `end_date` se calculează. Planuri suprapuse permise (avertisment în interfață). Copia se editează ca un șablon, cu datele sincron; doar antrenamentele `PLANNED` se modifică. „Schimbă începutul" și ștergerea doar cât timp totul e `PLANNED`; „Încheie" șterge `PLANNED` de azi înainte (fusul clientului), `status = ENDED` + `ended_at`, doar citire. În calendar antrenamentele din plan se comportă ca programările (mutare doar în intervalul planului, actualizează `day_index`; ștergerea le scoate din plan). Modificările șablonului nu ajung la copii. Totul în fila „Planuri” (Șabloane / Clienți). Acces după #31. Clientul își vede planul în 3c |
| 40 | Antrenamentele clientului (slice 3c) | Clientul își loghează antrenamentele **live**: pornește un antrenament `PLANNED` cu data de azi sau din trecut (fusul clientului; cele viitoare doar se văd), bifează fiecare set cu valorile reale (repetări, kg, RPE, precompletate din plan; fiecare bifă se salvează imediat) și poate lăsa seturi nebifate; nu adaugă seturi sau exerciții și nu înlocuiește exerciții. Cel mult un antrenament `IN_PROGRESS` per client; „Anulează" îl readuce la `PLANNED` doar cât timp nu e bifat niciun set. „Finalizează" cere cel puțin un set bifat și cere opțional efortul (1–10, `perceived_exertion`), stelele (1–5, `feedback`) și un comentariu (`client_notes`); stelele se pot da și ulterior, o singură dată. „Omite" (motiv opțional în `client_notes`) face antrenamentul `SKIPPED`, final ca `COMPLETED`. Un antrenament `PLANNED` din trecut apare ca **ratat** (calculat, nu stocat). Doar relația `ACTIVE` permite acțiunile clientului; la `PAUSED` / `ENDED` clientul își vede antrenamentele doar pentru citire. Coach-ul modifică doar antrenamentele `PLANNED` (și la programări) și vede rezultatele în calendar și în planul clientului (stare, ratat, stele, planificat vs. realizat). La logare clientul vede notele coach-ului, pauza ca text și „Data trecută" (valorile din ultimul antrenament finalizat cu același exercițiu). Aplicația clientului: Acasă („Azi”), Antrenamente (Viitoare / Istoric), Profil. **După schimbarea coach-ului** clientul vede în Acasă, Viitoare și Istoric doar antrenamentele coach-ului curent; un antrenament `IN_PROGRESS` rămas de la coach-ul anterior rămâne înghețat (doar citire, deschis doar prin link, în nicio listă) și nu blochează pornirea altuia. Fără coach curent (relația `ENDED`), clientul își vede toate antrenamentele, doar pentru citire. Fără cronometru de pauză și fără notificări (slice 8) |
| 41 | Progresul clientului (slice 2b) | Măsurători fără poze (pozele și MinIO rămân neconstruite). Clientul și coach-ul cu relație `ACTIVE` adaugă măsurători (greutate, procent de grăsime, circumferințele talie / șolduri / piept / braț / coapsă, notă; cel puțin o valoare); doar autorul modifică sau șterge, iar intrările unui coach care nu mai e cel curent rămân doar pentru citire. Clientul își adaugă măsurători și fără coach. Măsurătoarea are doar ziua (`measured_on`, implicit azi în fusul clientului, nu în viitor); circumferințele sunt coloane separate, nu `jsonb`. Acces după #31 (coach-ul nou vede tot istoricul). Aceeași pagină „Progres” pentru coach și client: grafic pe metrică (3 luni / 6 luni / 1 an / tot), schimbarea pe interval și istoricul; un card de progres pe pagina de profil și „Progres” în meniul clientului |
| 42 | Jurnalul de audit (slice 2c) | Doar pistă în backend, fără API și fără interfață. Se înregistrează: citirea notelor de sănătate de către coach (`ACCESS_MEDICAL_INFO`; citirile proprii ale clientului nu), crearea / modificarea / ștergerea profilului, notelor de sănătate, obiectivelor și măsurătorilor (de oricine), login reușit și eșuat (`LOGIN_FAILED`), schimbarea și resetarea parolei, pauza / reluarea / încheierea relației coach–client. Antrenamentele și planurile nu se auditează. `details` conține doar numele câmpurilor modificate, coduri de stare și motive, niciodată valori; la un login eșuat nu se salvează emailul. Rândul se scrie în aceeași tranzacție cu modificarea; loginul eșuat și citirea notelor se scriu în tranzacție proprie. La ștergerea contului rândurile rămân, cu `actor_user_id` / `subject_user_id` = null (FK `ON DELETE SET NULL`) și `ip_address` golit (8.2) |
| 43 | Compoziția corporală | Măsurătoarea primește masa grasă (kg), masa musculară (%) și masa musculară (kg), lângă greutate și procentul de grăsime; toate opționale, introduse independent cum le afișează aparatul (InBody, Tanita etc.), fără calcul din greutate și fără verificări între câmpuri; o zecimală. Apar în dialog, istoric și grafic ca celelalte valori |
| 44 | Alimente, rețete și planuri alimentare (5a, 5b, 6a, 6b) | Coach-ii și clienții își adaugă alimentele (biblioteca globală a venit ulterior, #45) (per 100 g: kcal, proteine, carbohidrați, grăsimi, fibre opționale; o porție numită opțională, ex. „1 baton = 50 g”). Alimentele coach-ului și rețetele `SHARED_WITH_CLIENTS` sunt vizibile clienților lui curenți; alimentele clientului doar lui și coach-ului curent; clienții nu creează rețete. Șablonul de plan alimentar este un ciclu de 1–14 zile; atribuirea (client `ACTIVE`, început de azi înainte, 1–90 de zile, fără suprapunere) face o copie completă pe zile datate, ciclul repetându-se. O masă conține alimente și rețete (`meal_item` înlocuiește `meal_recipe`; `meal_item_ingredient` înlocuiește `meal_recipe_ingredient`). Planul clientului **este** ce mănâncă: clientul își editează copia (gramaje, porții, scoate, adaugă), iar coach-ul vede diferențele față de plan. Clientul editează de ieri înainte, coach-ul de azi înainte. „Încheie” (doar după început; înainte planul se șterge) șterge zilele de după azi și scurtează `length_days` până azi. Fără ținte și fără notificări în această versiune; jurnalul alimentar a venit ulterior și completează planul (#51) |
| 45 | Biblioteca de alimente | ~150 de alimente globale (`source = SYSTEM`) livrate prin migrare Flyway, valori per 100 g după USDA FoodData Central (domeniu public), carbohidrații fără fibre (convenția UE); specialitățile românești după etichete tipice. Nume în engleză în `food`, română în `food_translation` (cu `portion_name`); API-ul răspunde în limba cererii (Accept-Language, altfel limba salvată a utilizatorului), căutarea acoperă ambele nume. Doar citire pentru toți; `POST /foods/{id}/copy` copiază un aliment din bibliotecă în alimentele proprii. Lista: `scope = ALL | MINE | LIBRARY`, `owner = LIBRARY` |
| 46 | Ingredientele rețetelor (5b) | Ingredientele unei rețete sunt alimentele proprii nesterse ale coach-ului **și** alimentele din bibliotecă (`SYSTEM`), folosite direct, fără copiere. Un aliment șters de coach rămâne în rețetele care îl folosesc (API: `foodDeleted = true`) și poate rămâne la salvări, dar nu mai poate fi adăugat. Limba rețetei se setează la creare din limba cererii, fără câmp în editor. Modificarea unui aliment recalculează ingredientele și totalurile rețetelor care îl folosesc; dacă îi schimbă porția, ingredientele introduse în porții își păstrează gramele și pierd numărul de porții. O corectare prin migrare a unui aliment din bibliotecă trebuie să recalculeze și rețetele |
| 47 | Șabloanele de plan alimentar (6a) | Mesele din șablon folosesc alimentele proprii nesterse ale coach-ului, alimente din bibliotecă și rețetele proprii nesterse. Elementul rețetă are doar porții (0,25–20), ingredientele copiate sunt doar pentru citire în șablon. Salvarea zilei înlocuiește ziua și refotografiază valorile. Zilele: adaugă la sfârșit, duplică la sfârșit, șterge oricare (mutare; ultima zi rămâne), maximum 14. FK-urile către `food` / `recipe` din plan sunt amânate (`DEFERRABLE INITIALLY DEFERRED`), iar `FOOD_IN_USE` se verifică explicit în service |
| 48 | Planurile alimentare ale clienților (6b) | Livrare în două etape: 6b-1 = atribuirea șablonului (copie datată, ciclul se repetă: ziua `d` din ziua `d mod cycle_days`, valorile copiate devin `original_*`), lista planurilor clientului, încheierea și ștergerea, ecranul zilei doar pentru citire (client și coach); 6b-2 = modificările clientului și ale coach-ului, marcajele, `DAY_LOCKED`. Suprapunerea se verifică față de toate planurile clientului (ACTIVE și ENDED, orice coach), sub blocarea legăturii coach–client. Într-o copie a clientului se pot adăuga și alimente din bibliotecă (`SYSTEM`), pe lângă alimentele clientului și ale coach-ului |
| 49 | Modificările din planul clientului (6b-2) | Alimente permise într-o copie: din bibliotecă, ale clientului și cele nesterse ale coach-ului planului; rețete: cele nesterse ale coach-ului planului (clientul doar pe cele `SHARED_WITH_CLIENTS`). Clientul modifică doar planurile coach-ului său actual, cu relație `ACTIVE` (altfel 409 `RELATIONSHIP_NOT_ACTIVE`). Modificarea coach-ului pe un element sau ingredient **adăugat de client** schimbă doar valorile curente: rândul rămâne „adăugat de client” (`original_*` null). Clientul scoate un rând planificat cu `is_removed` (și îl poate pune la loc), dar nu-l poate șterge (409 `MEAL_ITEM_PLANNED`); coach-ul nu folosește `is_removed`, ci șterge. Schimbarea porțiilor unei rețete rescalează ingredientele nescoase și le golește `portion_count`. Fiecare modificare răspunde cu ziua întreagă |
| 50 | Ținta nutrițională și calculul (7) | Coach-ul cu relație `ACTIVE` calculează ținta pe server (previzualizare fără salvare, apoi salvare): BMR cu formula clientului × factorul de activitate (1,2 / 1,375 / 1,55 / 1,725 / 1,9) = TDEE; ajustare în % din TDEE (−40…+40, propusă din obiectivul activ: `WEIGHT_LOSS` −20, `MUSCLE_GAIN` +10, altfel 0); proteine și grăsimi în g/kg (implicit 1,8 și 0,8), carbohidrații primesc restul de kcal (sub 0 → `MACROS_EXCEED_KCAL`). Coach-ul poate modifica valorile finale (`MANUAL_OVERRIDE`, calculul se păstrează) sau poate introduce ținta manual (fără calcul). Ținta nouă e valabilă din ziua de azi a clientului, cea veche se închide ieri; a doua salvare în aceeași zi o înlocuiește. Lipsă profil / greutate / % grăsime → 409 `PROFILE_REQUIRED` / `WEIGHT_REQUIRED` / `BODY_FAT_REQUIRED`. Clientul vede ținta pe profil, iar ziua din Mese compară totalurile planificate cu ținta valabilă în acea zi. |
| 51 | Jurnalul alimentar | Jurnalul completează planul, nu îl înlocuiește: într-o zi cu plan copia rămâne ce a mâncat clientul (#44), iar clientul bifează fiecare masă „Mâncat” (`meal.eaten_at`, cere relație `ACTIVE` cu coach-ul planului, ca 6b) și adaugă extra (`food_diary_entry`: alimente permise ca în #49, în grame sau porții, sau rețete `SHARED_WITH_CLIENTS` în porții de rețetă, cu snapshot de nume și valori). Zilele fără plan se loghează liber pe tipuri de masă. Doar clientul scrie (azi și cele 7 zile dinainte, după ziua clientului; altfel 409 `DAY_NOT_LOGGABLE`), coach-ul `ACTIVE`/`PAUSED` citește. Extra și notele nu cer coach. Totalul mâncat = mesele bifate + extra, comparat cu ținta zilei (#50). `food_diary_entry` păstrează doar legături la `food` și `recipe` (fără `food_product_id`, `meal_item_id`, `meal_id`). Maximum 60 de extra pe zi; fără notificări și fără jurnal de audit |
| 52 | Prezentarea clientului (overview) | Agregat doar pentru citire, fără entitate nouă și fără migrare: un ecran per client care răspunde la „cum se descurcă clientul?” din datele existente (totalul mâncat față de ținta zilei #50/#51, mesele zilei, antrenamentele zilei, săptămâna și greutatea). Pentru client devine Home; pentru coach e primul card al paginii clientului, doar citire. Totul folosește ziua și săptămâna clientului (luni–duminică, `ClientToday`), și când se uită coach-ul. Ecranul arată o săptămână și o zi aleasă în ea; navigarea merge doar înapoi (nu în viitor), iar zilele viitoare nu se pot alege. Vizibilitatea antrenamentelor ca în #40: clientul vede antrenamentele coach-ului curent (sau toate, fără coach), coach-ul doar pe cele create de el pentru client (aceleași ca în calendarul lui). Accesul prin `ClientAccessPolicy` (citire): clientul sau coach-ul `ACTIVE`/`PAUSED`, altfel 404; ADMIN nu are acces. Acțiunile clientului pe antrenamente (Start / Continuă / Sari peste) rămân cele de pe Home și doar când are relație `ACTIVE`; „ratate” (#40) apar doar clientului, în ziua de azi |
| 53 | Tabloul coach-ului (dashboard) | Agregat doar pentru citire, fără entitate nouă și fără migrare: pagina de start a coach-ului, care răspunde la „cine are nevoie de mine?” pentru toți clienții lui. Contează doar clienții proprii (`coach_client` `ACTIVE` sau `PAUSED`) și invitațiile lui `PENDING`; `ENDED` nu apare nicăieri. Clienții `PAUSED` se numără doar în totalul de clienți, nu apar în listă și nu adaugă nimic la celelalte totaluri sau la „Azi”. Doar antrenamentele create de coach (`workout.coach_id`), ca în calendarul lui și în #52. Fiecare dată e cea a clientului (`ClientToday`; fus orar necunoscut sau invalid = UTC), calculată per client; săptămâna e luni–duminică. Motivele (praguri constante în `AttentionRules`): `MISSED_WORKOUTS` (≥ 1 antrenament `PLANNED` în ultimele 14 zile), `NO_FOOD_LOGGED` (țintă în vigoare azi și nicio mâncare înregistrată azi, ieri și alaltăieri; „mâncare” = o masă bifată sau cel puțin o intrare de jurnal, nu doar note), `OFF_TARGET` (în cele 7 zile dinaintea lui azi, cel puțin 3 zile cu mâncare și țintă, iar cele în ținta ±10 % sunt mai puțin de jumătate; regulă întreagă, fără virgulă mobilă), `NOTHING_SCHEDULED` (niciun antrenament `PLANNED` în următoarele 7 zile, azi inclus), `INVITATION_EXPIRED` (invitație `PENDING` expirată). Un client fără motive nu apare. Ordinea: clienții înaintea invitațiilor; clienții după numărul de motive (mai multe întâi), apoi cea mai veche problemă, nume, id; invitațiile după expirare. Accesul: doar `COACH` (403 pentru ceilalți) |
| 54 | Review-urile săptămânale ale coach-ului | Feedback de la coach la client, pe o săptămână calendaristică (luni–duminică după data clientului, `ClientToday`), nu pe un antrenament; decizia #13 (clientul evaluează antrenamentul) rămâne neschimbată. Entitatea `weekly_review` (8): un review per (client, coach, săptămână), cu un rating general 1–5 și un mesaj obligatoriu (tăiat de spații, 1–2000 de caractere după tăiere). Scrie (creează, modifică, șterge) doar coach-ul curent al clientului cu relație `ACTIVE`, doar propriile review-uri; `PAUSED` doar citește (#31), `ENDED` nu are acces, clientul și ADMIN nu scriu. Noul coach vede review-urile fostilor coach-i, doar citire (#34). Clientul își vede toate review-urile, de la orice coach, cu numele coach-ului, doar citire, și în `PAUSED`, după `ENDED` și fără coach. Orice eșec de acces e 404 (`CLIENT_NOT_FOUND`; `WEEKLY_REVIEW_NOT_FOUND` pentru un review lipsă, al altui client sau al altui coach). Săptămâna: luni (`WEEK_NOT_MONDAY`), nu după săptămâna curentă a clientului (`WEEK_IN_FUTURE`), suprapusă cu relația, adică `week_start + 6 >= started_at` ca dată în fusul clientului (`WEEK_BEFORE_RELATIONSHIP`); un al doilea review pentru aceeași săptămână dă 409 `WEEKLY_REVIEW_EXISTS` cu `existingId`; săptămâna unui review existent nu se schimbă. Se șterge odată cu contul clientului (8.2). Fără jurnal de audit (#42 acoperă datele de sănătate și de profil, nu conținutul de coaching), fără notificări, fără modificări în tabloul coach-ului |
| 55 | Feedback-ul zilnic al coach-ului pe alimentație | După ce verifică ce a mâncat clientul într-o zi, coach-ul dă un verdict (`ON_TRACK`, `PARTLY`, `OFF_TRACK`, obligatoriu) și un mesaj opțional pentru acea zi; clientul îl vede pe ecranul zilei de mese. Entitatea `nutrition_day_review` (8): un feedback per (client, coach, zi). Accesul ca la review-urile săptămânale (#54): scrie (`PUT` = creează sau înlocuiește, fără 409; `DELETE`) doar coach-ul curent cu relație `ACTIVE`, doar propriul feedback; `PAUSED` doar citește (#31), `ENDED` nu are acces, clientul și ADMIN nu scriu; noul coach vede feedback-ul fostilor coach-i, doar citire (#34); clientul îl vede pe tot, cu numele coach-ului, și în `PAUSED`, după `ENDED` și fără coach. Orice eșec de acces e 404 (`CLIENT_NOT_FOUND`; `NUTRITION_DAY_REVIEW_NOT_FOUND` la ștergerea unui feedback inexistent). Ziua: nu după ziua de azi a clientului (`DAY_IN_FUTURE`) și nu înainte de data la care a început relația curentă, în fusul clientului (`DAY_BEFORE_RELATIONSHIP`); contează doar ziua, nu dacă clientul a înregistrat ceva. Mesajul: tăiat de spații, gol = null, cel mult 2000 de caractere (puncte de cod) după tăiere (`TOO_LONG`). Se șterge odată cu contul clientului (8.2). Fără jurnal de audit, fără notificări, fără marcaje în banda săptămânii |
| 56 | Chatul coach–client | Mesagerie text între coach și clientul lui, cu livrare în timp real (STOMP), istoric, necitite și „văzut”. (1) O conversație este un rând `coach_client`, fără tabel nou; când clientul schimbă coach-ul, noua relație începe o conversație nouă. (2) Citesc doar cei doi din relație, în orice status: `ACTIVE`, `PAUSED` și `ENDED`; este o excepție deliberată de la „`ENDED` nu dă acces”, doar pentru acea conversație (coach-ul nu primește acces la alte date ale clientului); ADMIN nu citește niciodată mesaje; orice eșec de acces e 404 `CONVERSATION_NOT_FOUND`; accesul nu folosește `ClientAccessPolicy`. (3) Trimit ambii cât timp relația e `ACTIVE` sau `PAUSED` (chatul rămâne deschis în pauză, #31); într-o conversație `ENDED` trimiterea e 409 `CONVERSATION_ENDED`. (4) Textul: tăiat de spații, 1–2000 de puncte de cod Unicode (gol = `REQUIRED`, mai lung = `TOO_LONG`), CHECK în DB. (5) Mesajele sunt imuabile: fără editare sau ștergere. (6) `read_at` se setează pe mesajele celuilalt când cititorul deschide conversația (`POST …/read`), inclusiv într-o conversație `ENDED`; necitit = mesaj de la celălalt cu `read_at` nul. (7) Limită de 30 de mesaje pe minut per utilizator (`RATE_LIMITED`). Evenimentele live se trimit doar după commit, doar celor doi utilizatori, pe `/user/queue/chat`; JWT se verifică la `CONNECT`. Fără fișiere atașate, fără jurnal de audit, fără notificări (slice 8). Se șterge odată cu contul clientului (8.2). Dependență nouă în aplicație: `stomp_dart_client` |
| 57 | Ștergerea contului de client | Clientul își șterge singur contul și toate datele (8.2). (1) Doar `client`: `DELETE /me` de la `coach` sau ADMIN e 403 `ACCOUNT_DELETION_NOT_ALLOWED`; întrebarea #2 rămâne deschisă. (2) Confirmare cu parola și o bifă în aplicație; după ștergere un email scurt, doar cu prenumele, fără link și fără date. (3) Imediată și definitivă, fără perioadă de grație și fără soft delete; imutabilitatea (7.1) nu o blochează. (4) Parola greșită: 400 `INVALID_CURRENT_PASSWORD`, consumă limita de login (5 per email în 15 minute), apoi 429. (5) Ștergerea o face baza de date, prin cascadă; service-ul face explicit doar ce cascada nu acoperă: invitațiile folosite de client și, în `audit_log`, `ip_address` și `entity_id`; apoi `app_user`. (6) Invitațiile folosite se șterg; cele neacceptate rămân. (7) Rândurile de audit rămân anonimizate (#42): `actor_user_id` / `subject_user_id` null prin `ON DELETE SET NULL`, `ip_address` golit și `entity_id` null unde era id-ul clientului, în aceeași tranzacție; ștergerea nu se auditează. (8) Coach-ul nu este notificat; singurul semnal e evenimentul live `CONVERSATION_DELETED`. (9) Tokenurile de acces rămase sunt respinse printr-un registru în memorie (`DeletedUsers`) până expiră, iar sesiunile STOMP se închid; verificarea e un validator pe decoder-ul JWT comun (nu în converter-ul de autentificare, cum prevedea inițial designul), deci acoperă și REST, și `CONNECT`. (10) Orice FK spre `app_user`, direct sau printr-o tabelă care se șterge în cascadă de la el, e `ON DELETE CASCADE` sau `SET NULL` (`UserForeignKeyGuardTest`). În aplicație nu există o pagină separată de confirmare: delogare locală (fără `/auth/logout`) și un banner pe pagina de login. Pozele de progres (8.2 pasul 3) vin cu slice-ul de poze |
| 58 | Notificările în aplicație | Coach-ul și clientul văd ce a făcut celălalt și îi privește: un clopoțel cu numărul de necitite, o listă și o atingere care deschide ecranul potrivit. (1) Doar în aplicație: `channel` permite numai `IN_APP`; fără email, push, preferințe sau ștergere manuală. (2) Șapte tipuri (entitatea `notification`, 8): către coach `WORKOUT_COMPLETED`, `WORKOUT_SKIPPED`, `RECIPE_CUSTOMIZED`; către client `WORKOUT_ASSIGNED` (`PLAN` sau `BOOKING`), `MEAL_PLAN_ASSIGNED`, `WEEKLY_REVIEW_POSTED`, `NUTRITION_DAY_REVIEWED` (+2 din #59). Atribuirea unui plan e o singură notificare, nu una pe antrenament. `RECIPE_CUSTOMIZED` vine doar la modificările de ingrediente făcute de client (adăugare, grame, scoatere), nu la cele la nivel de element (porții, adăugarea sau scoaterea unui element întreg). Fără notificări pentru mesaje (au badge propriu), pentru acceptarea unei invitații, pentru editarea, mutarea sau ștergerea programărilor, planurilor și review-urilor, pentru stelele date ulterior sau către ADMIN. (3) Notificarea se scrie în aceeași tranzacție cu acțiunea (un rollback o anulează); livrarea live vine după commit. (4) Grupare: `RECIPE_CUSTOMIZED` e una per (coach, client, ziua mesei), `NUTRITION_DAY_REVIEWED` una per (client, ziua evaluată); o repetare actualizează rândul (`payload`, `related_user_id` cu noul actor, `created_at`, `read_at` = null), deci reapare sus, necitit, cu numele celui care a făcut ultima acțiune (ex. un coach nou care reevaluează o zi evaluată de fostul coach). (5) Nimeni nu e notificat despre propria acțiune. (6) Textul nu se stochează: aplicația îl compune din `type` + `payload` în limba curentă; numele vine live din `related_user_id`. (7) Păstrare 90 de zile de la `created_at`, citite sau nu; un job zilnic le șterge. (8) Ținte dispărute: serverul calculează `available` pentru fiecare element din listă. Rândurile coach-ului sunt indisponibile fără o relație curentă `ACTIVE` sau `PAUSED` cu clientul, iar cele de antrenament și dacă antrenamentul a fost șters; rândurile clientului doar dacă ținta a fost ștearsă (rămân disponibile și după `ENDED`); `NUTRITION_DAY_REVIEWED` e mereu disponibil. Un rând indisponibil afișează „Acest element nu mai este disponibil”, iar atingerea doar îl marchează citit. Noul coach nu vede notificări dinaintea relației lui. (9) Ștergerea contului (8.2): `user_id` și `related_user_id` sunt `ON DELETE CASCADE`. (10) API doar pentru COACH și CLIENT (ADMIN 403): listă paginată (schema `AppNotification`, `payload` = un singur obiect plat `NotificationPayload`, în backend un record cu câte o metodă factory per tip), număr de necitite, `read` (idempotent; al altcuiva sau inexistent = 404 `NOTIFICATION_NOT_FOUND`) și `read-all`. Live pe `/user/queue/notifications`, pe socket-ul existent, care rămâne doar de recepție (#56): abonarea e permisă doar la propriile `/user/queue/chat` și `/user/queue/notifications`. Aplicația recitește numărul de necitite prin REST la reconectare și după `read` / `read-all`, deci badge-ul e corect și fără socket. (11) Rutele: coach `/coach/notifications`, client `/notifications` (rutele clientului nu au prefix) |
| 59 | Sarcinile coach-ului | Coach-ul îi dă clientului sarcini unice („trimite măsurătorile până vineri”), cu o zi limită opțională; clientul le bifează, coach-ul vede ce e deschis, întârziat și făcut. Entitatea `task` (8). (1) Doar sarcini unice: fără repetare sau bifare zilnică, fără sarcini create de client, note la bifare, remindere, calendar sau tabloul coach-ului. (2) Clientul doar bifează și anulează bifa: `OPEN → DONE` (setează `completed_at`) și `DONE → OPEN` (îl golește), ambele idempotente; numai coach-ul creează, modifică și anulează. Anularea bifei e permisă chiar dacă apoi clientul are peste 50 de sarcini deschise (limita păzește doar crearea). (3) `due_date date` opțional (#37) înlocuiește `due_at timestamptz`; „întârziată” se calculează: `OPEN` și `due_date` înaintea zilei de azi a clientului. (4) Accesul coach-ului ca la #54, prin `ClientAccessPolicy`: creare / modificare / anulare doar pentru coach-ul curent cu relație `ACTIVE`; `PAUSED` doar citește (#31); `ENDED` nu are acces; orice eșec de acces e 404; noul coach vede sarcinile fostilor coach-i, doar citire (#34), și le modifică doar pe ale lui. (5) Modificarea (titlu, descriere, zi limită) doar în `OPEN`; `OPEN → CANCELLED` e definitivă; fără ștergere (o sarcină greșită se anulează); altfel 409 `TASK_NOT_OPEN`, și la bifarea uneia anulate. (6) Clientul își vede toate sarcinile, de la orice coach, cu numele coach-ului, și după `ENDED` sau fără coach; bifează și anulează bifa doar cu relație `ACTIVE` cu coach-ul acelei sarcini (ca #40, #51). Bifa fără drept (`PAUSED`, `ENDED`, fără coach, sarcina unui fost coach) și un coach care apelează bifarea primesc 404 `TASK_NOT_FOUND`. Bifarea și anularea ei blochează întâi rândul `coach_client` al clientului, apoi sarcina. (7) Validare: titlu tăiat de spații, 1–200 de caractere (`REQUIRED`, `TOO_LONG`); descriere tăiată de spații, gol = null, cel mult 2000 (`TOO_LONG`); o zi limită setată sau schimbată nu poate fi înaintea zilei de azi a clientului (`DUE_DATE_IN_PAST`; una păstrată poate fi în trecut); cel mult 50 de sarcini `OPEN` per client (409 `TOO_MANY_OPEN_TASKS`). (8) Notificări (#58): `TASK_ASSIGNED` către client la creare; `TASK_COMPLETED` către coach la bifare, una per (coach, client, ziua de azi a clientului), cheia `TASK_COMPLETED:<clientId>:<yyyy-mm-dd>`, cu datele ultimei bifări; modificarea, anularea și anularea bifei nu notifică. `TASK_ASSIGNED` e disponibilă cât timp sarcina există; `TASK_COMPLETED` cât timp coach-ul are o relație curentă (`ACTIVE` / `PAUSED`) și sarcina există. (9) Ștergerea contului (8.2): `client_id` și `coach_id` sunt `ON DELETE CASCADE` (`UserForeignKeyGuardTest`). (10) Fără jurnal de audit (#42 acoperă datele de sănătate și de profil, nu conținutul de coaching). (11) Când relația devine `ENDED` (de la coach sau de la client), sarcinile `OPEN` ale acelui coach pentru client devin `CANCELLED` în aceeași tranzacție (`updated_at` setat, `completed_at` null), fără notificare: altfel nimeni nu le-ar mai putea închide și ar ocupa limita de 50 a noului coach. Cele `DONE` rămân `DONE`; `PAUSED` nu anulează nimic. API sub `/clients/{clientId}/tasks` (COACH și CLIENT, clientul doar cu id-ul lui; ADMIN 403): lista deschisă (`GET …/tasks`: întâi cele cu zi limită, cea mai apropiată prima, apoi restul, cele noi primele) și istoricul paginat (`GET …/tasks/history`: făcute și anulate, cele închise recent primele) sunt două căi, în locul unui parametru `?state=`, ca fiecare operație să aibă un singur tip de răspuns. În aplicație: card „Tasks” pe pagina de profil a clientului (coach) și, în varianta clientului, pe Home; sarcina anulată apare „Cancelled by {coach}” la client și „Cancelled” la coach |
| 60 | Termeni, confidențialitate și acordul pentru date de sănătate | La înregistrare utilizatorul acceptă termenii, confirmă că a citit politica de confidențialitate și că are cel puțin 18 ani (`TERMS`); clientul își dă separat acordul explicit pentru datele de sănătate (`HEALTH_DATA`). Căsuțele nu sunt bifate dinainte. `user_consent` păstrează versiunea, limba contului și momentul. Versiunea curentă e o constantă pe server și în aplicație; o versiune trimisă diferită dă 409 `CONSENT_OUTDATED`. Cine nu a acceptat versiunea curentă (conturi vechi sau texte schimbate) primește 403 `CONSENT_REQUIRED` la tot în afară de cont, autentificare și invitații, iar aplicația arată ecranul de acord. ADMIN nu are nevoie de acord. Retragerea acordului înseamnă ștergerea contului (8.2): aplicația nu poate funcționa fără aceste date. Exportul datelor și ștergerea contului de coach se cer prin email |
| 61 | Zona de administrare | Proprietarul platformei vede cine o folosește și poate acționa asupra unui cont, fără să vadă date de sănătate sau conținut. (1) Aceeași aplicație și același login: ADMIN ajunge pe `/admin`; rolul îl impune API-ul (`/api/v1/admin/**`), rutarea din aplicație e doar comoditate. (2) Admin-ul vede: nume, email, rol, status, limbă, momentele înregistrării, verificării și ultimei activități; la coach numărul de clienți curenți; la client numele coach-ului curent și statusul relației. Nimic altceva: fără profil, date de sănătate, planuri, jurnal, sarcini, review-uri sau mesaje, și nici numărul lor. (3) Relația curentă înseamnă `ACTIVE` sau `PAUSED`; cele `ENDED` și invitațiile în așteptare nu apar. (4) Ultima activitate = cel mai recent dintre `last_login_at` și cel mai nou `refresh_token.created_at` (înregistrarea nu setează `last_login_at`, iar sesiunile se reînnoiesc săptămâni fără login); null dacă nu există niciunul. (5) Suspendare: `PENDING | ACTIVE → SUSPENDED`, idempotentă; revocă toate refresh token-urile, fără email. Accesul se încheie imediat: decodarea JWT verifică statusul la fiecare cerere (REST și `CONNECT` STOMP), socket-urile de chat deschise se închid cu `ERROR` „Account suspended”, iar unul care se conectează în timpul suspendării e refuzat. Refresh-ul răspunde 403 `ACCOUNT_SUSPENDED` pentru orice token autentic al unui cont suspendat, chiar și revocat, deci aplicația afișează mesajul de suspendare. (6) Reactivare: `SUSPENDED → ACTIVE` dacă `email_verified_at` e setat, altfel `→ PENDING`; idempotentă; utilizatorul se autentifică din nou. (7) Suspendarea unui coach nu schimbă nimic pentru clienții lui (relații, planuri, istoric și chat rămân); invitațiile lui nu pot fi folosite (409 `COACH_UNAVAILABLE`) și merg din nou după reactivare, dacă nu au expirat. (8) Retrimiterea emailului de verificare doar pentru `PENDING` (altfel 409 `USER_NOT_PENDING`), cu aceeași limită ca a utilizatorului: 3 pe oră per cont, apoi 429. (9) Conturile ADMIN sunt în afara zonei: nu sunt listate sau numărate, iar orice apel `/admin/users/{id}` pe unul dă 404 `USER_NOT_FOUND`, deci un admin nu se poate bloca singur. (10) Comutatorul de înregistrare a coach-ilor stă în `app_setting` (8): fără rând se aplică `COACH_SIGNUP_ENABLED` din mediu, după prima schimbare contează doar rândul. Schimbări simultane la aceeași valoare contează ca una singură. (11) Audit (#42): suspendarea, reactivarea, retrimiterea și comutatorul scriu câte un rând cu admin-ul ca actor; apelurile care nu schimbă nimic și citirea listelor nu scriu. Contul proprietarului (un coach fără clienți și fără conținut) devine ADMIN o singură dată, cu `deploy/make-admin.sh` (vezi `docs/deployment.md`), păstrându-și parola. În afara acestui slice: vizualizarea jurnalului de audit, resetarea parolei de către admin, alimentele, exercițiile și traducerile globale, ștergerea conturilor de coach, mai mulți admini din aplicație, autentificarea în doi pași |
| 62 | Ștergerea unui client de către admin | ADMIN șterge definitiv contul unui client: `DELETE /admin/users/{id}`, în orice status, cu aceeași ștergere ca `DELETE /me` (8.2, #57). (1) Confirmă cu propria parolă; una greșită dă 400 `INVALID_CURRENT_PASSWORD` și consumă din limita lui de login. (2) Un `coach` nu poate fi șters: 409 `ACCOUNT_DELETION_NOT_ALLOWED` (întrebarea #2); un cont ADMIN răspunde 404. (3) Clientul primește un email cu text propriu (șters de administrator). (4) Se scrie un rând de audit `DELETE` / `app_user` cu admin-ul ca actor, fără `entity_id`, subiect sau detalii. |
| 63 | Autentificarea în doi pași pentru admin | Cine află parola admin-ului sau îi intră în email tot nu poate intra în `/admin`. (1) Opțională; se gestionează doar de ADMIN (`/admin/two-factor…`), dar se aplică oricărui cont care o are pornită: contează rândul din `user_two_factor`, nu rolul. (2) Coduri TOTP (RFC 6238): SHA-1, 6 cifre, 30 de secunde, cu perioada anterioară și cea următoare acceptate; un cod merge o singură dată (`last_used_step`). (3) Pornire: parola → cheia, ca text și cod QR → primul cod o confirmă și se consumă; până atunci nu se aplică nimic, iar o nouă pornire înlocuiește cheia neconfirmată. La confirmare se închid celelalte sesiuni (un access token deja emis merge până expiră, cel mult 15 minute). (4) 10 coduri de rezervă `XXXXX-XXXXX`, arătate o singură dată, fiecare valabil o dată; cele noi le înlocuiesc pe toate cele vechi. (5) La autentificare și la resetarea parolei, `code` e opțional în cerere: fără el, 403 `TWO_FACTOR_REQUIRED` și nu se schimbă nimic; parola se verifică prima. (6) Oprirea și codurile de rezervă noi cer parola și un cod (din aplicație sau de rezervă). (7) Cod greșit: 400 `INVALID_TWO_FACTOR_CODE`, niciodată 401; 5 per cont în 15 minute, la un loc pentru toate acțiunile, apoi 429; un cod corect nu consumă din limită. Parolele greșite consumă din limita de login. (8) Stări nepotrivite: 409 `TWO_FACTOR_ALREADY_ON`, `TWO_FACTOR_NOT_STARTED`, `TWO_FACTOR_OFF`. (9) Cheia e criptată, iar codurile de rezervă sunt HMAC, cu chei derivate din `TWO_FACTOR_KEY`: o copie a bazei de date nu e de ajuns. (10) Telefon și coduri pierdute: se oprește de pe server, cu `deploy/reset-two-factor.sh`. (11) Email la pornire și la oprire; audit (#42): `UPDATE` / `app_user` cu motivul `TWO_FACTOR_ON`, `TWO_FACTOR_OFF` sau `TWO_FACTOR_BACKUP_CODES`, iar un cod greșit la autentificare e `LOGIN_FAILED` cu motivul `INVALID_TWO_FACTOR_CODE`. În afara acestui slice: coach-ii și clienții, passkeys, coduri prin SMS sau email, „ține minte acest dispozitiv” |
| 64 | Avertisment când parola e cunoscută | La un cont cu autentificarea în doi pași pornită, cine introduce parola corectă, dar nu termină pasul al doilea (cod lipsă, greșit sau peste limită), lasă un rând în `unfinished_sign_in`. (1) Dacă autentificarea se termină de la aceeași adresă de rețea înainte de verificare, rândul se șterge; altfel, după 10 minute (verificare în fiecare minut), proprietarul primește un email cu ora și adresa primei încercări. (2) O autentificare de la o adresă nu ascunde încercările de la alta. (3) Cel mult un email în 24 de ore per cont. (4) Resetarea sau schimbarea parolei șterge rândurile și limita de 24 de ore. (5) Proprietarul poate primi emailul și din cauza lui, dacă se oprește la pasul al doilea sau schimbă rețeaua. Nu se scrie nimic nou în audit. |
| 65 | Profilul de cont: avatar, email și parolă | Coach-ul și clientul își administrează contul din profil, deschis de pe avatar. (1) Un avatar e un nume, nu un fișier: `app_user.avatar` ține o cheie ca `coach-bear`, iar aplicația include `app/assets/avatars/coach-bear.webp`; o pictogramă nouă cere doar o versiune nouă a aplicației. (2) Serverul verifică formatul cheii, nu existența pictogramei: `^[a-z0-9_-]{1,40}$`. Aplicația arată inițialele pentru null și pentru orice cheie necunoscută. (3) Avatarul îl văd utilizatorul și cine îi primește deja numele printr-o relație coach–client; o conversație veche îl arată în continuare lângă nume. (4) Schimbarea emailului se confirmă de pe adresa nouă; până atunci adresa veche rămâne pentru autentificare și toate emailurile. (5) Cererea cere parola curentă; una greșită e `INVALID_CURRENT_PASSWORD` și consumă din limita de login. O cerere nouă o înlocuiește pe cea anterioară. (6) Linkul e de unică folosință, valabil 1 oră și merge fără autentificare. (7) Confirmarea, într-o singură tranzacție: setează emailul nou și `email_verified_at` = acum, `PENDING` devine `ACTIVE`, invalidează tokenurile `PASSWORD_RESET` și `EMAIL_VERIFICATION` nefolosite și revocă toate refresh token-urile. Un access token deja emis merge până expiră (cel mult 15 minute). (8) Utilizatorii `PENDING` își pot schimba emailul: așa se repară o adresă scrisă greșit la înregistrare. (9) O adresă folosită dă 409 `EMAIL_TAKEN`, la cerere și la confirmare; constrângerea unică decide o cursă. (10) Confirmarea pleacă la adresa nouă. La cerere, adresa veche primește o înștiințare, dar numai dacă a fost confirmată (`email_verified_at` setat): o adresă scrisă greșit poate aparține unui străin. Înștiințarea spune ce e de făcut dacă nu a fost el: resetarea parolei, care anulează schimbarea; dacă emailul de resetare nu vine, adresa a fost deja schimbată și scrie la adresa de contact din politica de confidențialitate. Înștiințarea nu conține adresa nouă. Retrimiterea trimite doar confirmarea. (11) Limită: 3 emailuri de confirmare pe oră per cont, cereri și retrimiteri la un loc, apoi 429; se numără după verificarea parolei și înainte de căutarea adresei. (12) Schimbarea sau resetarea parolei anulează o schimbare de email în așteptare. (13) Schimbarea parolei folosește `POST /me/password`: sesiunea curentă rămâne, celelalte sunt revocate. (14) ADMIN primește 403 la endpoint-urile de schimbare a emailului (emailul lui face parte din autentificarea în doi pași și din scripturile de pe server), iar aplicația nu îi oferă pagina de profil. (15) Audit (#42): o schimbare confirmată scrie `UPDATE` / `app_user` cu `{"fields": ["email"]}`, niciodată adresele; schimbările de avatar și de nume nu se auditează. În afara acestui slice: fotografii încărcate, avataruri în calendar, notificări, zona de administrare și previzualizarea invitației, editarea descrierii și specializărilor coach-ului, autentificarea în doi pași pentru coach-i și clienți |

### Notă privind datele personale
Se pornește de la decizia „fără reguli GDPR". Totuși, platforma stochează și așa date cu caracter personal (nume, email, greutate, măsurători corporale, fotografii de progres, mesaje, note despre accidentări), iar dacă utilizatorii sunt în UE, GDPR se aplică indiferent de cât de puține date se colectează. Nu e o problemă de arhitectură, dar pentru un lansament public merită un minim practic: politică de confidențialitate și termeni, acord la înregistrare, posibilitatea ca utilizatorul să-și șteargă contul și să-și exporte datele, acces strict pe roluri, HTTPS și parole hash-uite. Acestea nu schimbă modelul de mai sus (sunt în mare parte funcționalități de cont), dar e bine de știut. Pentru certitudine, consultă un specialist juridic; acesta nu este sfat juridic.

---

## 10. Întrebări rămase deschise

1. **Schimbare de coach – decis (#34):** datele aparțin clientului, deci noul coach vede istoricul lui (profil, note de sănătate, obiective, măsurători, antrenamente finalizate, jurnal), dar **nu** mesajele dintre client și fostul coach. Intrările scrise de fostul coach nu mai pot fi editate de nimeni; pot fi doar închise / dezactivate.
2. **Ștergerea contului de coach:** ce se întâmplă cu planurile deja atribuite clienților? Propunere: ștergerea e permisă doar după ce clienții sunt detașați; planurile rămân clientului, cu `coach_id` null.
3. **Rolul ADMIN – rezolvat pentru slice-ul de administrare (#61):** vede conturile (doar date de cont), suspendă / reactivează, șterge clienți (#62), retrimite emailul de verificare și deschide sau închide înregistrarea coach-ilor. Fără acces la datele clienților. Alimentele și exercițiile globale și traducerile rămân pentru un slice ulterior.
4. **Poze de progres:** limite (dimensiune maximă, formate acceptate, număr per client) și regiune de hosting (în UE)?
5. **Traduceri conținut global:** *răspuns parțial (decizia #33):* seed-ul de exerciții este în engleză, scris pentru proiect, iar traducerea în română vine ulterior. Pentru alimente (decizia #45): biblioteca are nume în română și engleză din prima zi (`food_translation`).
6. **Rate limiting în spatele unui proxy – rezolvat:** profilul `prod` folosește `server.forward-headers-strategy=native`, deci `ClientIp` primește adresa reală din `X-Forwarded-For`, acceptată doar de la adrese private (Caddy). Portul backend-ului nu se publică niciodată (vezi `docs/deployment.md`).
7. **Rate limiter în memorie:** contoarele sunt într-un singur proces (o singură instanță, decizia din slice 1). Un atacator cu multe chei distincte poate crește harta și costul curățării. De revăzut împreună cu punctul 6 (limită de dimensiune sau un store partajat, ex. Redis, dacă rulăm mai multe instanțe).
8. **Blocarea țintită a unui cont:** oricine știe emailul unui utilizator poate consuma limitele per email (login 5/15 min, resetare parolă 3/oră) și îl poate bloca temporar. Opțiuni ulterioare: cheie email + IP, CAPTCHA după câteva eșecuri.
9. **Refresh fără perioadă de grație:** reutilizarea unui refresh token rotit revocă toată familia (decizia D3). Două taburi sau un retry după timeout deloghează utilizatorul. Propunere: în aplicația Flutter, un singur refresh în curs, partajat între taburi; perioadă de grație pe server doar dacă problema apare în practică.
10. **Utilizator `SUSPENDED` cu access token valid – rezolvat (#61):** statusul se verifică la decodarea JWT, deci la fiecare cerere REST și la `CONNECT` STOMP; un token deja emis e respins imediat.
11. **Căutare fără diacritice în lista de clienți:** acum căutarea ignoră doar majusculele („catalin" nu găsește „Cătălin"). Necesită extensia `unaccent` (o migrare cu `CREATE EXTENSION`, care pe unele hosturi gestionate cere drepturi). De decis înainte de deploy.

---

## 11. Ordinea propusă de implementare

1. `app_user` (roluri COACH/CLIENT/ADMIN), `coach_profile`, `coach_client`, autentificare JWT, localizare ro/en
2. `client_profile`, `medical_info`, `goal`, `progress_measurement`, `progress_photo` (+ storage), `audit_log`
3. Antrenamente ← **MVP**, în sub-slice-uri:
   - 3a: `exercise` (biblioteca de exerciții: globale + proprii ale coach-ului)
   - 3b-1: `workout`, `workout_exercise`, `workout_set` (biblioteca de antrenamente a coach-ului)
   - 3b-cal: calendarul de antrenamente (coach-ul programează pentru un client o copie a unui antrenament din bibliotecă într-o zi; vizualizare săptămână/lună)
   - 3b-cal-2: ora și durata opționale ale programărilor; săptămâna ca grilă pe ore
   - 3b-2: `workout_plan` (planuri-șablon: grilă săptămâni × zile cu copii ale antrenamentelor din bibliotecă)
   - 3b-3: atribuirea planului la client (copie profundă) și editarea copiei; antrenamentele datate apar în același calendar
   - 3c: antrenamentele clientului (logare live a seturilor, finalizare/omitere, `feedback`; decizia #40)
4. `message`: chatul coach–client prin WebSocket/STOMP (decizia #56, slice-ul `chat`) + ștergerea contului de client (8.2, decizia #57): făcut
5. Alimente și rețete (decizia #44; făcut înaintea slice-ului 4, la alegerea utilizatorului):
   - 5a: `food` (alimentele coach-ului și ale clientului)
   - 5b: `recipe`, `recipe_ingredient`
   - biblioteca de alimente: `food_translation` + ~150 de alimente `SYSTEM` (decizia #45)
   - mai târziu: `food_product`, `barcode` (+ import extern)
6. Planuri alimentare:
   - 6a: `meal_plan`, `meal_plan_day`, `meal`, `meal_item`, `meal_item_ingredient` (șabloane: ciclu de zile)
   - 6b: atribuirea la client (copie pe zile datate), ecranul zilei pentru client, vizualizarea coach-ului cu diferențe
   - jurnalul alimentar (`food_diary`, `food_diary_entry`): făcut, decizia #51
   - prezentare per client (overview, decizia #52), apoi tabloul coach-ului pentru toți clienții (decizia #53): făcut
   - review-urile săptămânale ale coach-ului (`weekly_review`, decizia #54)
   - feedback-ul zilnic al coach-ului pe alimentație (`nutrition_day_review`, decizia #55)
7. `nutrition_target`, `calculation` (toate formulele; decizia #50)
8. `task`, `calendar_event`, `appointment`, `reschedule_request`, `notification`:
   - notificări în aplicație (decizia #58): făcut
   - `task` (decizia #59): făcut
   - `calendar_event`, `appointment`, `reschedule_request`: rămase de făcut
