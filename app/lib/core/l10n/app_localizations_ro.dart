// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appName => 'Ana Fit Lab';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Parolă';

  @override
  String get newPasswordLabel => 'Parolă nouă';

  @override
  String get confirmPasswordLabel => 'Confirmă parola';

  @override
  String get firstNameLabel => 'Prenume';

  @override
  String get lastNameLabel => 'Nume';

  @override
  String get passwordHint => '10–64 de caractere';

  @override
  String get showPassword => 'Arată parola';

  @override
  String get hidePassword => 'Ascunde parola';

  @override
  String get goToLogin => 'Mergi la autentificare';

  @override
  String get goHome => 'Mergi la pagina principală';

  @override
  String get retry => 'Reîncearcă';

  @override
  String get cantReachServer => 'Nu ne putem conecta la server';

  @override
  String get loginTitle => 'Conectează-te';

  @override
  String get loginButton => 'Conectează-te';

  @override
  String get forgotPasswordLink => 'Ai uitat parola?';

  @override
  String get newCoachPrompt => 'Antrenor nou?';

  @override
  String get createAccountLink => 'Creează un cont';

  @override
  String get sessionEndedNotice =>
      'Sesiunea ta s-a încheiat. Conectează-te din nou.';

  @override
  String get accountSuspendedNotice => 'Contul tău este suspendat.';

  @override
  String get registerTitle => 'Creează-ți contul de antrenor';

  @override
  String get registerButton => 'Creează cont';

  @override
  String get haveAccountPrompt => 'Ai deja un cont?';

  @override
  String get signInLink => 'Conectează-te';

  @override
  String joinTitle(String coachName) {
    return 'Te alături antrenamentelor lui $coachName';
  }

  @override
  String get joinButton => 'Creează cont și alătură-te';

  @override
  String joinSignedIn(String email) {
    return 'Ești conectat ca $email';
  }

  @override
  String get joinSignOut => 'Deconectează-te pentru a crea un cont nou';

  @override
  String get verifyingEmail => 'Se confirmă emailul…';

  @override
  String get emailConfirmedTitle => 'Email confirmat';

  @override
  String get emailConfirmedText => 'Contul tău este gata.';

  @override
  String get forgotTitle => 'Resetează-ți parola';

  @override
  String get forgotText => 'Introdu adresa de email și îți trimitem un link.';

  @override
  String get forgotButton => 'Trimite linkul de resetare';

  @override
  String get forgotSent =>
      'Dacă există un cont pentru acest email, am trimis un link pentru resetarea parolei.';

  @override
  String get resetTitle => 'Setează o parolă nouă';

  @override
  String get resetButton => 'Setează parola nouă';

  @override
  String get roleCoach => 'Antrenor';

  @override
  String get roleClient => 'Client';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get signOut => 'Deconectează-te';

  @override
  String pendingBanner(String email) {
    return 'Confirmă-ți emailul – am trimis un link la $email';
  }

  @override
  String get resend => 'Retrimite';

  @override
  String get resent => 'Trimis';

  @override
  String get linkInviteExpiredTitle => 'Această invitație a expirat';

  @override
  String get linkInviteExpiredText => 'Cere antrenorului tău una nouă.';

  @override
  String get linkInviteUsedTitle => 'Această invitație a fost deja folosită';

  @override
  String get linkInviteUsedText => 'Dacă ai folosit-o tu, conectează-te.';

  @override
  String get linkInviteRevokedTitle => 'Această invitație nu mai este valabilă';

  @override
  String get linkInviteRevokedText => 'Cere antrenorului tău una nouă.';

  @override
  String get linkInviteNotFoundTitle => 'Nu am găsit această invitație';

  @override
  String get linkInviteNotFoundText => 'Verifică linkul și încearcă din nou.';

  @override
  String get linkCoachUnavailableTitle =>
      'Antrenorul tău nu este disponibil momentan';

  @override
  String get linkCoachUnavailableText =>
      'Încearcă mai târziu sau contactează-ți antrenorul.';

  @override
  String get linkVerifyInvalidTitle =>
      'Acest link de confirmare este invalid sau a expirat';

  @override
  String get linkVerifyAlreadyConfirmed => 'Emailul tău este deja confirmat.';

  @override
  String get linkVerifyResendText => 'Îți putem trimite un link nou.';

  @override
  String get linkResetInvalidTitle =>
      'Acest link de resetare este invalid sau a expirat';

  @override
  String get linkResetAction => 'Solicită un link nou';

  @override
  String get error_UNKNOWN => 'Ceva nu a mers bine. Încearcă din nou.';

  @override
  String get error_NETWORK =>
      'Nu ne putem conecta la server. Verifică conexiunea.';

  @override
  String get error_INTERNAL_ERROR =>
      'Ceva nu a mers bine din partea noastră. Încearcă din nou mai târziu.';

  @override
  String get error_INVALID_CREDENTIALS => 'Emailul sau parola sunt incorecte.';

  @override
  String get error_ACCOUNT_SUSPENDED => 'Contul tău este suspendat.';

  @override
  String error_RATE_LIMITED(int minutes) {
    return 'Prea multe încercări. Încearcă din nou peste $minutes min.';
  }

  @override
  String get error_COACH_SIGNUP_CLOSED =>
      'Momentan nu se pot crea conturi noi de coach. Dacă ești client, folosește linkul de invitație de la coach-ul tău.';

  @override
  String get legalTerms => 'Termeni de utilizare';

  @override
  String get legalPrivacy => 'Politica de confidențialitate';

  @override
  String legalVersionLine(String version) {
    return 'Versiunea din $version';
  }

  @override
  String get consentTerms =>
      'Accept termenii de utilizare, am citit politica de confidențialitate și am cel puțin 18 ani.';

  @override
  String get consentHealthData =>
      'Sunt de acord ca datele mele de sănătate (de exemplu greutate, măsurători și accidentări) să fie prelucrate și văzute de coach-ul meu.';

  @override
  String get consentMissing =>
      'Bifează căsuța pentru a continua. Toate căsuțele afișate sunt necesare ca să folosești aplicația.';

  @override
  String get consentTitle => 'Înainte să continui';

  @override
  String get consentIntro =>
      'Te rugăm să citești termenii și politica de confidențialitate și să confirmi că ești de acord.';

  @override
  String get consentContinue => 'Continuă';

  @override
  String get legalSectionTitle => 'Confidențialitate și acord';

  @override
  String get legalSectionText =>
      'Îți poți retrage oricând acordul pentru datele de sănătate. Aplicația nu poate funcționa fără aceste date, deci retragerea înseamnă ștergerea contului, mai jos.';

  @override
  String get error_CONSENT_REQUIRED =>
      'Acceptă termenii și acordurile necesare pentru a continua.';

  @override
  String get error_CONSENT_OUTDATED =>
      'Termenii s-au schimbat. Reîncarcă pagina și citește versiunea nouă.';

  @override
  String get error_EMAIL_TAKEN => 'Există deja un cont cu acest email.';

  @override
  String get error_ALREADY_HAS_COACH => 'Acest cont are deja un antrenor.';

  @override
  String get error_REQUIRED => 'Câmp obligatoriu';

  @override
  String get error_TOO_LONG => 'Prea lung';

  @override
  String get error_INVALID_EMAIL => 'Introdu un email valid';

  @override
  String get error_PASSWORD_POLICY => 'Folosește 10–64 de caractere';

  @override
  String get error_PASSWORDS_DONT_MATCH => 'Parolele nu coincid';

  @override
  String get error_INVALID_LOCALE => 'Această limbă nu este acceptată.';

  @override
  String get error_INVALID_TIMEZONE => 'Acest fus orar nu este acceptat.';

  @override
  String get error_INVALID_AVATAR => 'Acest avatar nu este valid.';

  @override
  String get error_EMAIL_UNCHANGED => 'Aceasta este deja adresa ta de email.';

  @override
  String get error_NO_PENDING_EMAIL_CHANGE =>
      'Nu există nicio schimbare de email care așteaptă confirmarea.';

  @override
  String get error_INVITE_EXPIRED => 'Această invitație a expirat.';

  @override
  String get error_INVITE_USED => 'Această invitație a fost deja folosită.';

  @override
  String get error_INVITE_REVOKED => 'Această invitație nu mai este valabilă.';

  @override
  String get error_INVITE_NOT_FOUND => 'Nu am găsit această invitație.';

  @override
  String get error_COACH_UNAVAILABLE =>
      'Antrenorul tău nu este disponibil momentan.';

  @override
  String get error_INVALID_TOKEN => 'Acest link este invalid sau a expirat.';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navClients => 'Clienți';

  @override
  String get navWorkouts => 'Antrenamente';

  @override
  String get navNutrition => 'Nutriție';

  @override
  String get nutritionTabRecipes => 'Rețete';

  @override
  String get nutritionTabFoods => 'Alimente';

  @override
  String get foodsLoadError => 'Nu am putut încărca alimentele.';

  @override
  String get navMessages => 'Mesaje';

  @override
  String get clientNavHome => 'Acasă';

  @override
  String get clientNavWorkouts => 'Antrenamente';

  @override
  String get mealsBackToMeals => 'Înapoi la mese';

  @override
  String get clientNavMeals => 'Mese';

  @override
  String get clientNavProgress => 'Progres';

  @override
  String get progressTitle => 'Progres';

  @override
  String get progressAdd => 'Adaugă măsurătoare';

  @override
  String get progressEmpty => 'Nicio măsurătoare încă';

  @override
  String get progressEmptyRange => 'Nicio măsurătoare în această perioadă';

  @override
  String get progressNeedTwo => 'Adaugă încă o măsurătoare ca să vezi graficul';

  @override
  String get progressMetricWeight => 'Greutate';

  @override
  String get progressMetricBodyFat => 'Grăsime corporală';

  @override
  String get progressMetricFatMass => 'Masă grasă';

  @override
  String get progressMetricMusclePct => 'Masă musculară (%)';

  @override
  String get progressMetricMuscleMass => 'Masă musculară (kg)';

  @override
  String get progressHistoryMuscle => 'Masă musculară';

  @override
  String get progressMetricWaist => 'Talie';

  @override
  String get progressMetricHips => 'Șolduri';

  @override
  String get progressMetricChest => 'Piept';

  @override
  String get progressMetricArm => 'Braț';

  @override
  String get progressMetricThigh => 'Coapsă';

  @override
  String get progressRange3m => '3L';

  @override
  String get progressRange6m => '6L';

  @override
  String get progressRange1y => '1A';

  @override
  String get progressRangeAll => 'Tot';

  @override
  String progressChangeInRange(String change, String range) {
    return '$change în $range';
  }

  @override
  String get progressRangeWords3m => '3 luni';

  @override
  String get progressRangeWords6m => '6 luni';

  @override
  String get progressRangeWords1y => '1 an';

  @override
  String get progressRangeWordsAll => 'total';

  @override
  String progressBy(String name) {
    return 'de $name';
  }

  @override
  String get progressByYou => 'de tine';

  @override
  String get progressByDeleted => 'de un cont șters';

  @override
  String get progressEdit => 'Editează';

  @override
  String get progressDelete => 'Șterge';

  @override
  String get progressCardTitle => 'Progres';

  @override
  String get progressView => 'Vezi progresul';

  @override
  String progressLatestWeight(String value, String date) {
    return '$value · $date';
  }

  @override
  String progressSinceFirst(String change, String date) {
    return '$change din $date';
  }

  @override
  String progressLastEntry(String date) {
    return 'Ultima măsurătoare: $date';
  }

  @override
  String get progressDeleteConfirm => 'Ștergi această măsurătoare?';

  @override
  String get measurementDate => 'Data';

  @override
  String get measurementWeight => 'Greutate (kg)';

  @override
  String get measurementBodyFat => 'Grăsime corporală (%)';

  @override
  String get measurementBodyComposition => 'Compoziție corporală';

  @override
  String get measurementFatMass => 'Masă grasă (kg)';

  @override
  String get measurementMusclePct => 'Masă musculară (%)';

  @override
  String get measurementMuscleMass => 'Masă musculară (kg)';

  @override
  String get measurementCircumferences => 'Circumferințe (cm)';

  @override
  String get measurementNotes => 'Note';

  @override
  String get measurementNeedValue => 'Introdu cel puțin o valoare';

  @override
  String get measurementInvalidNumber => 'Introdu un număr';

  @override
  String get clientNavProfile => 'Profil';

  @override
  String get clientNavMessages => 'Mesaje';

  @override
  String get openMenu => 'Deschide meniul';

  @override
  String get clientsTitle => 'Clienți';

  @override
  String get addClientButton => '+ Adaugă client';

  @override
  String get addClientNeedsVerifiedEmail =>
      'Confirmă-ți emailul ca să poți adăuga clienți.';

  @override
  String get clientsSearchHint => 'Caută după nume sau email';

  @override
  String get clientsStatusAll => 'Toate stările';

  @override
  String get clientsStatusFilter => 'Stare';

  @override
  String get clientStatusInvited => 'Invitat';

  @override
  String get clientStatusActive => 'Activ';

  @override
  String get clientStatusPaused => 'În pauză';

  @override
  String get clientStatusEnded => 'Încheiat';

  @override
  String get clientsColumnName => 'Nume';

  @override
  String get clientsColumnEmail => 'Email';

  @override
  String get clientsColumnStatus => 'Stare';

  @override
  String get clientsColumnInvited => 'Data invitației';

  @override
  String clientsInvitationExpires(String date) {
    return 'Expiră pe $date';
  }

  @override
  String get clientsInvitationExpired => 'Invitație expirată';

  @override
  String get clientsNoName => '(fără nume)';

  @override
  String get clientsEmptyTitle => 'Încă nu ai clienți';

  @override
  String get clientsEmptyBody =>
      'Adaugă un client și trimite-i linkul de invitație. După ce se alătură, apare aici.';

  @override
  String get clientsInviteFirst => 'Invită primul client';

  @override
  String get clientsNoMatchTitle => 'Niciun client nu corespunde filtrelor';

  @override
  String get clientsClearFilters => 'Șterge filtrele';

  @override
  String get clientsLoadError => 'Nu am putut încărca clienții.';

  @override
  String get exercisesLoadError => 'Nu am putut încărca exercițiile.';

  @override
  String clientsRange(int from, int to, int total) {
    return '$from–$to din $total';
  }

  @override
  String get previousPage => 'Pagina anterioară';

  @override
  String get nextPage => 'Pagina următoare';

  @override
  String get invitationActions => 'Acțiuni invitație';

  @override
  String get addClientTitle => 'Adaugă client';

  @override
  String get addClientIntro =>
      'Creăm un link personal de invitație. Nu se trimite niciun email – tu trimiți linkul.';

  @override
  String get fullNameLabel => 'Nume complet';

  @override
  String get cancel => 'Anulează';

  @override
  String get createInvitation => 'Creează invitația';

  @override
  String invitationLinkTitle(String name) {
    return 'Link de invitație pentru $name';
  }

  @override
  String get invitationLinkOnce =>
      'Copiază linkul acum și trimite-l clientului. După ce închizi fereastra, nu îl vei mai putea vedea.';

  @override
  String invitationLinkExpires(String date) {
    return 'Valabil până pe $date.';
  }

  @override
  String get copyLink => 'Copiază linkul';

  @override
  String get linkCopied => 'Copiat';

  @override
  String get done => 'Gata';

  @override
  String get regenerateLink => 'Regenerează linkul';

  @override
  String get regenerateConfirmTitle => 'Regenerezi linkul?';

  @override
  String regenerateConfirmBody(String name) {
    return 'Linkul actual pentru $name nu va mai funcționa și se creează unul nou, valabil 7 zile.';
  }

  @override
  String get regenerate => 'Regenerează';

  @override
  String get cancelInvitation => 'Anulează invitația';

  @override
  String get cancelInvitationConfirmTitle => 'Anulezi invitația?';

  @override
  String cancelInvitationConfirmBody(String name) {
    return '$name nu se va mai putea alătura cu acest link.';
  }

  @override
  String get keepInvitation => 'Păstrează';

  @override
  String get invitationCancelled => 'Invitația a fost anulată.';

  @override
  String get error_INVITE_NOT_PENDING => 'Invitația nu mai este în așteptare.';

  @override
  String get error_INVITE_ALREADY_PENDING =>
      'Ai deja o invitație în așteptare pentru acest email.';

  @override
  String get error_ALREADY_YOUR_CLIENT =>
      'Această persoană este deja clientul tău.';

  @override
  String get error_EMAIL_NOT_VERIFIED => 'Confirmă-ți mai întâi emailul.';

  @override
  String get clientActions => 'Acțiuni client';

  @override
  String get pauseClient => 'Pune în pauză';

  @override
  String get resumeClient => 'Reia';

  @override
  String get endRelationship => 'Încheie colaborarea';

  @override
  String endRelationshipConfirmTitle(String name) {
    return 'Închei colaborarea cu $name?';
  }

  @override
  String get endRelationshipConfirmBody =>
      'Acțiunea este definitivă. Nu vei mai avea acces la datele acestui client, iar el se va putea alătura altui antrenor.';

  @override
  String get keepClient => 'Păstrează clientul';

  @override
  String relationshipPaused(String name) {
    return 'Colaborarea cu $name a fost pusă în pauză.';
  }

  @override
  String relationshipResumed(String name) {
    return 'Colaborarea cu $name a fost reluată.';
  }

  @override
  String relationshipEnded(String name) {
    return 'Colaborarea cu $name a fost încheiată.';
  }

  @override
  String get error_INVALID_RELATIONSHIP_TRANSITION =>
      'Statusul clientului s-a schimbat între timp. Lista este acum actualizată.';

  @override
  String get error_CLIENT_NOT_FOUND =>
      'Acest client nu mai este legat de tine.';

  @override
  String get sex_MALE => 'Bărbat';

  @override
  String get sex_FEMALE => 'Femeie';

  @override
  String get activityLevel_SEDENTARY => 'Sedentar';

  @override
  String get activityLevel_LIGHT => 'Ușor activ';

  @override
  String get activityLevel_MODERATE => 'Moderat activ';

  @override
  String get activityLevel_ACTIVE => 'Activ';

  @override
  String get activityLevel_VERY_ACTIVE => 'Foarte activ';

  @override
  String get bmrFormula_MIFFLIN_ST_JEOR => 'Mifflin-St Jeor';

  @override
  String get bmrFormula_HARRIS_BENEDICT_ORIGINAL =>
      'Harris-Benedict (original)';

  @override
  String get bmrFormula_HARRIS_BENEDICT_REVISED =>
      'Harris-Benedict (revizuită)';

  @override
  String get bmrFormula_KATCH_MCARDLE => 'Katch-McArdle';

  @override
  String get bmrFormula_CUNNINGHAM => 'Cunningham';

  @override
  String get bmrFormula_SCHOFIELD => 'Schofield';

  @override
  String get bmrFormula_OXFORD => 'Oxford';

  @override
  String get diet_VEGETARIAN => 'Vegetarian';

  @override
  String get diet_VEGAN => 'Vegan';

  @override
  String get diet_PESCATARIAN => 'Pescatarian';

  @override
  String get healthNoteType_INJURY => 'Accidentare';

  @override
  String get healthNoteType_LIMITATION => 'Limitare';

  @override
  String get healthNoteType_OTHER => 'Altele';

  @override
  String get goalType_WEIGHT_LOSS => 'Slăbire';

  @override
  String get goalType_MUSCLE_GAIN => 'Creștere în masă musculară';

  @override
  String get goalType_MAINTENANCE => 'Menținere';

  @override
  String get goalType_PERFORMANCE => 'Performanță';

  @override
  String get goalType_CUSTOM => 'Personalizat';

  @override
  String get goalUnit_KG => 'kg';

  @override
  String get goalUnit_CM => 'cm';

  @override
  String get goalUnit_PERCENT => '%';

  @override
  String get goalStatus_ACTIVE => 'Activ';

  @override
  String get goalStatus_ACHIEVED => 'Atins';

  @override
  String get goalStatus_ABANDONED => 'Abandonat';

  @override
  String get error_CLIENT_PROFILE_NOT_FOUND =>
      'Acest client nu și-a completat încă profilul.';

  @override
  String get error_BMR_FORMULA_COACH_ONLY =>
      'Doar antrenorul poate schimba formula BMR.';

  @override
  String get error_NOT_AUTHOR => 'Doar autorul poate edita această intrare.';

  @override
  String get error_HEALTH_NOTE_NOT_FOUND =>
      'Această notă de sănătate nu mai există.';

  @override
  String get error_GOAL_NOT_FOUND => 'Acest obiectiv nu mai există.';

  @override
  String get error_GOAL_CLOSED =>
      'Acest obiectiv este deja închis și nu mai poate fi modificat.';

  @override
  String get error_MEASUREMENT_NOT_FOUND => 'Măsurătoarea nu a fost găsită.';

  @override
  String get error_OUT_OF_RANGE =>
      'Valoarea este în afara intervalului permis.';

  @override
  String get error_IN_FUTURE => 'Data nu poate fi în viitor.';

  @override
  String get error_IN_PAST => 'Data nu poate fi în trecut.';

  @override
  String get error_UNIT_INCOMPLETE =>
      'Introdu valoarea țintă împreună cu unitatea.';

  @override
  String get error_DESCRIPTION_REQUIRED => 'Adaugă o descriere.';

  @override
  String get error_INVALID_STATUS_TRANSITION =>
      'Această schimbare de status nu este permisă.';

  @override
  String get clientBackToClients => 'Clienți';

  @override
  String get clientReadOnlyBadge => 'Doar citire';

  @override
  String get profileSectionTitle => 'Profil';

  @override
  String get healthNotesSectionTitle => 'Note de sănătate';

  @override
  String get goalsSectionTitle => 'Obiective';

  @override
  String get profileNotCompleted =>
      'Acest client nu și-a completat încă profilul.';

  @override
  String get profileNotCompletedOwn => 'Nu ți-ai completat încă profilul.';

  @override
  String get completeProfile => 'Completează profilul';

  @override
  String get editProfile => 'Editează';

  @override
  String get profileFormTitle => 'Profilul clientului';

  @override
  String get profileFormTitleOwn => 'Profilul meu';

  @override
  String get profileBirthDate => 'Data nașterii';

  @override
  String get profileSex => 'Sex';

  @override
  String get profileHeight => 'Înălțime (cm)';

  @override
  String get profileActivityLevel => 'Nivel de activitate';

  @override
  String get profileDiet => 'Preferință alimentară';

  @override
  String get profileDietNone => 'Niciuna';

  @override
  String get profileBmrFormula => 'Formula BMR';

  @override
  String get save => 'Salvează';

  @override
  String get edit => 'Editează';

  @override
  String get clearDate => 'Șterge data';

  @override
  String authorLine(String name, String role) {
    return '$name · $role';
  }

  @override
  String get authorFormerUser => 'Fost utilizator';

  @override
  String get addHealthNote => 'Adaugă notă';

  @override
  String get healthNotesEmpty => 'Nicio notă de sănătate încă.';

  @override
  String get healthNoteFormTitleAdd => 'Adaugă notă de sănătate';

  @override
  String get healthNoteFormTitleEdit => 'Editează nota de sănătate';

  @override
  String get healthNoteFieldType => 'Tip';

  @override
  String get healthNoteFieldDescription => 'Descriere';

  @override
  String get healthNoteFieldSince => 'Din';

  @override
  String healthNoteSince(String date) {
    return 'Din $date';
  }

  @override
  String get healthNoteInactive => 'Inactivă';

  @override
  String get healthNoteDeactivate => 'Marchează inactivă';

  @override
  String get healthNoteReactivate => 'Marchează activă';

  @override
  String get addGoal => 'Adaugă obiectiv';

  @override
  String get goalsEmpty => 'Niciun obiectiv încă.';

  @override
  String get goalFormTitleAdd => 'Adaugă obiectiv';

  @override
  String get goalFormTitleEdit => 'Editează obiectivul';

  @override
  String get goalFieldType => 'Tip';

  @override
  String get goalFieldDescription => 'Descriere';

  @override
  String get goalFieldStart => 'Valoare de start';

  @override
  String get goalFieldTarget => 'Valoare țintă';

  @override
  String get goalFieldUnit => 'Unitate';

  @override
  String get goalFieldTargetDate => 'Data țintă';

  @override
  String get goalUnitNone => 'Niciuna';

  @override
  String goalTargetDate(String date) {
    return 'Data țintă: $date';
  }

  @override
  String get goalMarkAchieved => 'Marchează atins';

  @override
  String get goalAbandon => 'Abandonează';

  @override
  String get goalAchieveConfirmTitle => 'Marchezi obiectivul ca atins?';

  @override
  String get goalAbandonConfirmTitle => 'Abandonezi acest obiectiv?';

  @override
  String get goalCloseConfirmBody =>
      'Obiectivul va fi închis și nu va mai putea fi modificat.';

  @override
  String get homeCompleteProfileTitle => 'Completează-ți profilul';

  @override
  String get homeCompleteProfileBody =>
      'Antrenorul tău are nevoie de câteva detalii pentru a-ți face planul.';

  @override
  String get homeMyProfile => 'Profilul meu';

  @override
  String get muscle_CHEST => 'Piept';

  @override
  String get muscle_BACK => 'Spate';

  @override
  String get muscle_SHOULDERS => 'Umeri';

  @override
  String get muscle_BICEPS => 'Biceps';

  @override
  String get muscle_TRICEPS => 'Triceps';

  @override
  String get muscle_FOREARMS => 'Antebrațe';

  @override
  String get muscle_ABS => 'Abdomen';

  @override
  String get muscle_OBLIQUES => 'Oblici';

  @override
  String get muscle_GLUTES => 'Fesieri';

  @override
  String get muscle_QUADRICEPS => 'Cvadricepși';

  @override
  String get muscle_HAMSTRINGS => 'Ischiogambieri';

  @override
  String get muscle_CALVES => 'Gambe';

  @override
  String get muscle_ADDUCTORS => 'Adductori';

  @override
  String get muscle_ABDUCTORS => 'Abductori';

  @override
  String get muscle_FULL_BODY => 'Tot corpul';

  @override
  String get equipment_BARBELL => 'Halteră';

  @override
  String get equipment_DUMBBELL => 'Gantere';

  @override
  String get equipment_KETTLEBELL => 'Kettlebell';

  @override
  String get equipment_MACHINE => 'Aparat';

  @override
  String get equipment_CABLE => 'Scripete';

  @override
  String get equipment_BODYWEIGHT => 'Greutatea corpului';

  @override
  String get equipment_BAND => 'Bandă elastică';

  @override
  String get equipment_SMITH_MACHINE => 'Aparat Smith';

  @override
  String get equipment_EZ_BAR => 'Bară EZ';

  @override
  String get equipment_OTHER => 'Altele';

  @override
  String get exerciseValueUnknown => 'Necunoscut';

  @override
  String get workoutsTabExercises => 'Exerciții';

  @override
  String get exercisesSearchHint => 'Caută exerciții';

  @override
  String get exercisesFilterMuscle => 'Grupă musculară';

  @override
  String get exercisesFilterEquipment => 'Echipament';

  @override
  String get exercisesFilterAny => 'Oricare';

  @override
  String get exercisesScopeAll => 'Toate';

  @override
  String get exercisesScopeGlobal => 'Bibliotecă';

  @override
  String get exercisesScopeMine => 'Exercițiile mele';

  @override
  String get exercisesNew => 'Exercițiu nou';

  @override
  String get exercisesEmpty => 'Nu ai încă niciun exercițiu.';

  @override
  String get exercisesEmptyFiltered =>
      'Niciun exercițiu nu corespunde filtrelor.';

  @override
  String get exercisesClearFilters => 'Șterge filtrele';

  @override
  String get exerciseMineBadge => 'Al meu';

  @override
  String get exerciseDuplicate => 'Duplică';

  @override
  String get exerciseEdit => 'Editează';

  @override
  String get exerciseDelete => 'Șterge';

  @override
  String get exerciseDeleteConfirmTitle => 'Ștergi acest exercițiu?';

  @override
  String get exerciseDeleteConfirmBody =>
      'Dispare din biblioteca ta. Antrenamentele care îl folosesc continuă să funcționeze.';

  @override
  String get exerciseDeleted => 'Exercițiul a fost șters.';

  @override
  String get exerciseDeletedNote =>
      'Acest exercițiu a fost șters. Rămâne vizibil aici deoarece antrenamentele îl pot folosi încă.';

  @override
  String get exerciseNotFound =>
      'Acest exercițiu nu există sau nu îți este disponibil.';

  @override
  String get exerciseBackToList => 'Înapoi la exerciții';

  @override
  String get exerciseBackToExercise => 'Înapoi la exercițiu';

  @override
  String get exerciseNoMedia => 'Încă nu există video sau imagine.';

  @override
  String get exerciseNoInstructions => 'Încă nu există instrucțiuni.';

  @override
  String get exerciseFormNewTitle => 'Exercițiu nou';

  @override
  String get exerciseFormEditTitle => 'Editează exercițiul';

  @override
  String get exerciseFieldName => 'Nume';

  @override
  String get exerciseFieldPrimary => 'Grupa musculară principală';

  @override
  String get exerciseFieldSecondary => 'Grupe musculare secundare';

  @override
  String get exerciseFieldEquipment => 'Echipament';

  @override
  String get exerciseEquipmentNone => 'Fără echipament';

  @override
  String get exerciseFieldInstructions => 'Instrucțiuni';

  @override
  String get exerciseSave => 'Salvează';

  @override
  String get error_EXERCISE_NOT_FOUND =>
      'Acest exercițiu nu există sau nu îți este disponibil.';

  @override
  String get error_EXERCISE_READ_ONLY =>
      'Exercițiile din bibliotecă nu pot fi modificate. Duplică-l pentru a-ți face propria copie.';

  @override
  String get error_SECONDARY_INCLUDES_PRIMARY =>
      'Grupele secundare nu pot include grupa principală.';

  @override
  String get error_DUPLICATE_VALUES =>
      'Fiecare valoare poate fi aleasă o singură dată.';

  @override
  String get workoutsTabWorkouts => 'Antrenamente';

  @override
  String get workoutsSearchHint => 'Caută antrenamente';

  @override
  String get workoutsCreate => 'Creează antrenament';

  @override
  String get workoutsEmptyTitle => 'Nu ai creat încă niciun antrenament.';

  @override
  String get workoutsEmptyBody =>
      'Construiește antrenamente de la zero; le vei putea folosi apoi ca șabloane pentru planurile clienților.';

  @override
  String get workoutsNoMatches => 'Niciun antrenament nu corespunde căutării.';

  @override
  String get workoutsClearSearch => 'Șterge căutarea';

  @override
  String workoutExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de exerciții',
      few: '$count exerciții',
      one: '1 exercițiu',
    );
    return '$_temp0';
  }

  @override
  String workoutUpdated(String date) {
    return 'Actualizat $date';
  }

  @override
  String get workoutDuplicate => 'Duplică';

  @override
  String get workoutDelete => 'Șterge';

  @override
  String get workoutDeleteConfirmTitle => 'Ștergi antrenamentul?';

  @override
  String workoutDeleteConfirmBody(String name) {
    return '„$name” va fi șters definitiv.';
  }

  @override
  String get workoutDeleted => 'Antrenament șters.';

  @override
  String get workoutDuplicated => 'Copie creată.';

  @override
  String get workoutNewTitle => 'Antrenament nou';

  @override
  String get workoutFieldName => 'Numele antrenamentului';

  @override
  String get workoutFieldDescription => 'Descriere';

  @override
  String get workoutSave => 'Salvează';

  @override
  String get workoutSaved => 'Antrenament salvat.';

  @override
  String get workoutCancel => 'Anulează';

  @override
  String workoutExercisesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de exerciții adăugate',
      few: '$count exerciții adăugate',
      one: '1 exercițiu adăugat',
      zero: 'Niciun exercițiu adăugat',
    );
    return '$_temp0';
  }

  @override
  String get workoutEmptyEditor => 'Adaugă exerciții din bibliotecă.';

  @override
  String get workoutAddExercise => 'Adaugă exercițiu';

  @override
  String get workoutPickerTitle => 'Biblioteca de exerciții';

  @override
  String get workoutPickerLoadMore => 'Încarcă mai multe';

  @override
  String get workoutCollapseAll => 'Restrânge tot';

  @override
  String get workoutExpandAll => 'Extinde tot';

  @override
  String get workoutRest => 'Pauză (s)';

  @override
  String get workoutCoachNotes => 'Note pentru client';

  @override
  String get workoutSetNumber => '#';

  @override
  String get workoutSetType => 'Tip';

  @override
  String get workoutReps => 'Rep.';

  @override
  String get workoutWeight => 'kg';

  @override
  String get workoutRpe => 'RPE';

  @override
  String get workoutAddSet => 'Adaugă set';

  @override
  String get workoutRemoveSet => 'Elimină setul';

  @override
  String get workoutRemoveExercise => 'Elimină exercițiul';

  @override
  String get workoutGroupWithNext => 'Grupează cu următorul';

  @override
  String get workoutUngroup => 'Degrupează';

  @override
  String get workoutSuperset => 'Superset';

  @override
  String workoutSetsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de seturi',
      few: '$count seturi',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String get workoutExerciseDeleted => 'Șters';

  @override
  String get workoutNotFound => 'Antrenamentul nu a fost găsit.';

  @override
  String get workoutBackToList => 'Înapoi la antrenamente';

  @override
  String get workoutDiscardTitle => 'Renunți la modificări?';

  @override
  String get workoutDiscardBody => 'Modificările nesalvate se vor pierde.';

  @override
  String get workoutDiscard => 'Renunță';

  @override
  String get workoutKeepEditing => 'Continuă editarea';

  @override
  String get workoutCollapse => 'Restrânge';

  @override
  String get workoutExpand => 'Extinde';

  @override
  String get workoutReorder => 'Trage pentru a reordona';

  @override
  String get setType_WARMUP => 'Încălzire';

  @override
  String get setType_WORKING => 'De lucru';

  @override
  String get setType_DROP => 'Drop';

  @override
  String get setType_FAILURE => 'Până la epuizare';

  @override
  String get error_WORKOUT_NOT_FOUND => 'Antrenamentul nu a fost găsit.';

  @override
  String get error_EXERCISE_NOT_AVAILABLE =>
      'Acest exercițiu nu poate fi adăugat.';

  @override
  String get error_SUPERSET_INVALID =>
      'Un superset are nevoie de cel puțin două exerciții consecutive.';

  @override
  String get error_TOO_MANY => 'Prea multe elemente.';

  @override
  String get workoutsTabPlans => 'Planuri';

  @override
  String get plansNew => 'Plan nou';

  @override
  String get plansSearchHint => 'Caută planuri';

  @override
  String get plansEmpty =>
      'Nu ai creat încă niciun plan. Planurile îți organizează antrenamentele pe săptămâni și pot fi atribuite mai târziu clienților.';

  @override
  String get plansNoMatches => 'Niciun plan nu se potrivește căutării.';

  @override
  String planSummary(int weeks, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks de săptămâni',
      few: '$weeks săptămâni',
      one: '1 săptămână',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de antrenamente',
      few: '$count antrenamente',
      one: '1 antrenament',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get planName => 'Numele planului';

  @override
  String get planDescription => 'Descriere';

  @override
  String get planDetailsTitleNew => 'Plan nou';

  @override
  String get planDetailsTitleEdit => 'Detaliile planului';

  @override
  String get planEditDetails => 'Editează detaliile';

  @override
  String get planDeleteTitle => 'Ștergi planul?';

  @override
  String planDeleteBody(String name) {
    return '„$name” și toate antrenamentele lui vor fi șterse.';
  }

  @override
  String get planDuplicated => 'Plan duplicat';

  @override
  String get planDeleted => 'Plan șters';

  @override
  String planWeekTitle(int n) {
    return 'Săptămâna $n';
  }

  @override
  String get planAddWeek => 'Adaugă săptămână';

  @override
  String get planDuplicateWeek => 'Duplică săptămâna';

  @override
  String get planDeleteWeek => 'Șterge săptămâna';

  @override
  String planDeleteWeekTitle(int n) {
    return 'Ștergi săptămâna $n?';
  }

  @override
  String get planDeleteWeekBody =>
      'Antrenamentele ei vor fi șterse, iar săptămânile de după urcă cu o poziție.';

  @override
  String get planAddWorkout => 'Adaugă antrenament';

  @override
  String get planMoveTo => 'Mută în…';

  @override
  String get planMove => 'Mută';

  @override
  String get planRemove => 'Elimină';

  @override
  String get planRemoveTitle => 'Elimini antrenamentul?';

  @override
  String get planRemoveBody =>
      'Modificările făcute în această copie se vor pierde.';

  @override
  String get planEmptyHint => 'Adaugă antrenamente cu +.';

  @override
  String planWeekDayLabel(int week, String weekday) {
    return 'Săptămâna $week, $weekday';
  }

  @override
  String get planBackToList => 'Înapoi la planuri';

  @override
  String get planBackToPlan => 'Înapoi la plan';

  @override
  String get planKindTemplates => 'Șabloane';

  @override
  String get planKindClients => 'Clienți';

  @override
  String get planPhaseUpcoming => 'Urmează';

  @override
  String get planPhaseCurrent => 'În curs';

  @override
  String get planPhaseFinished => 'Terminat';

  @override
  String get planPhaseEnded => 'Încheiat';

  @override
  String get planPaused => 'În pauză';

  @override
  String get planAssign => 'Atribuie clientului';

  @override
  String planAssignTitle(String name) {
    return 'Atribuie „$name”';
  }

  @override
  String get planStartDate => 'Început (luni)';

  @override
  String planEndsOn(String date) {
    return 'Se termină $date';
  }

  @override
  String planOverlapWarning(String names) {
    return 'Clientul are deja un plan în aceste săptămâni: $names';
  }

  @override
  String get planHasHistory =>
      'Planul are antrenamente efectuate; încheie-l în loc să-l ștergi.';

  @override
  String get planClientFilterAll => 'Toți clienții';

  @override
  String get error_PLAN_DAY_FULL => 'Această zi are deja 5 antrenamente.';

  @override
  String get error_PLAN_MAX_WEEKS =>
      'Un plan poate avea cel mult 52 de săptămâni.';

  @override
  String get error_PLAN_LAST_WEEK =>
      'Un plan are nevoie de cel puțin o săptămână.';

  @override
  String get error_WORKOUT_PLAN_NOT_FOUND => 'Acest plan nu mai există.';

  @override
  String get error_PLAN_ENDED =>
      'Planul a fost încheiat și nu mai poate fi modificat.';

  @override
  String get error_WORKOUT_NOT_PLANNED =>
      'Clientul a început sau a terminat deja acest antrenament, deci nu mai poate fi modificat.';

  @override
  String get error_PLAN_NOT_TEMPLATE =>
      'Doar șabloanele pot fi atribuite sau duplicate.';

  @override
  String get workoutsTabCalendar => 'Calendar';

  @override
  String get calendarToday => 'Azi';

  @override
  String get calendarWeek => 'Săptămână';

  @override
  String get calendarMonth => 'Lună';

  @override
  String get calendarPrevious => 'Înapoi';

  @override
  String get calendarNext => 'Înainte';

  @override
  String get calendarLoadError => 'Calendarul nu s-a putut încărca.';

  @override
  String calendarMore(int count) {
    return '+$count în plus';
  }

  @override
  String get calendarAnyTime => 'Oricând';

  @override
  String get calendarPreviousDay => 'Ziua anterioară';

  @override
  String get calendarNextDay => 'Ziua următoare';

  @override
  String get calendarPaused => 'În pauză';

  @override
  String get calendarEmptyHint =>
      'Niciun antrenament programat în această perioadă.';

  @override
  String get calendarNoClients =>
      'Adaugă un client ca să poți programa antrenamente.';

  @override
  String get workoutStatusInProgress => 'În desfășurare';

  @override
  String get workoutStatusCompleted => 'Finalizat';

  @override
  String get workoutStatusSkipped => 'Omis';

  @override
  String get calendarBook => 'Programează antrenament';

  @override
  String get calendarAllClients => 'Toți clienții';

  @override
  String get bookClient => 'Client';

  @override
  String get bookDate => 'Data';

  @override
  String get bookWorkout => 'Antrenament';

  @override
  String get bookSubmit => 'Programează';

  @override
  String get bookEmptyLibrary => 'Biblioteca de antrenamente este goală.';

  @override
  String get bookCreateWorkout => 'Creează antrenament';

  @override
  String get bookSetTime => 'Setează ora';

  @override
  String get bookStartTime => 'Ora de început';

  @override
  String get bookDuration => 'Durată';

  @override
  String bookDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get bookEndsAfterMidnight => 'Se termină după miezul nopții.';

  @override
  String bookDoneAt(String workout, String client, String date, String time) {
    return '$workout programat pentru $client pe $date la $time';
  }

  @override
  String bookDone(String workout, String client, String date) {
    return '$workout programat pentru $client pe $date';
  }

  @override
  String get bookOpen => 'Deschide';

  @override
  String get bookClientGone => 'Acest client nu mai poate fi programat.';

  @override
  String get bookingDelete => 'Șterge programarea';

  @override
  String bookingDeleteConfirm(String workout, String client, String date) {
    return 'Elimini $workout din calendarul lui $client pe $date?';
  }

  @override
  String get bookingDeleted => 'Programare ștearsă.';

  @override
  String get bookingCompletedBanner =>
      'Antrenamentele finalizate nu mai pot fi modificate.';

  @override
  String get bookingSkippedBanner => 'Clientul a omis acest antrenament.';

  @override
  String get bookingInProgressBanner => 'Clientul face acest antrenament acum.';

  @override
  String get bookingPausedBanner =>
      'Clientul este în pauză: programarea poate fi doar vizualizată.';

  @override
  String get bookingGone => 'Această programare nu mai poate fi editată.';

  @override
  String get bookingChangeDate => 'Schimbă data';

  @override
  String get bookingBackToCalendar => 'Înapoi la calendar';

  @override
  String get bookingTimeLabel => 'Ora';

  @override
  String bookingClientTime(String zone) {
    return 'ora clientului ($zone)';
  }

  @override
  String get planChangeStart => 'Schimbă începutul…';

  @override
  String get planEnd => 'Încheie planul…';

  @override
  String get planEndTitle => 'Încheie planul?';

  @override
  String get planEndAction => 'Încheie planul';

  @override
  String get planEndConfirm =>
      'Antrenamentele planificate de azi înainte vor fi șterse.';

  @override
  String get planDelete => 'Șterge planul…';

  @override
  String get planEndedBanner =>
      'Planul a fost încheiat și nu mai poate fi modificat.';

  @override
  String get planPausedBanner =>
      'Relația cu acest client este în pauză; planul este doar pentru citire.';

  @override
  String planWeekDates(int n, String range) {
    return 'Săptămâna $n · $range';
  }

  @override
  String get bookingDateOutOfPlan => 'Alege o zi din intervalul planului';

  @override
  String bookingFromPlan(String name) {
    return 'Din planul $name';
  }

  @override
  String get error_WORKOUT_SET_NOT_FOUND => 'Seria nu a fost găsită.';

  @override
  String get error_RELATIONSHIP_NOT_ACTIVE =>
      'Colaborarea cu antrenorul nu este activă, deci acest lucru nu poate fi modificat acum.';

  @override
  String get error_WORKOUT_STATUS_CONFLICT =>
      'Acțiunea nu este posibilă în starea actuală a antrenamentului. Reîncarcă și încearcă din nou.';

  @override
  String get error_WORKOUT_NOT_STARTED_YET =>
      'Acest antrenament este programat pentru o zi viitoare.';

  @override
  String get error_ANOTHER_WORKOUT_IN_PROGRESS =>
      'Ai deja un antrenament în desfășurare. Termină-l sau anulează-l mai întâi.';

  @override
  String get error_SETS_LOGGED =>
      'Ai înregistrat deja serii, deci antrenamentul nu mai poate fi anulat. Termină-l în schimb.';

  @override
  String get error_NO_SETS_LOGGED =>
      'Înregistrează cel puțin o serie înainte de a termina antrenamentul.';

  @override
  String get error_ALREADY_RATED => 'Ai evaluat deja acest antrenament.';

  @override
  String get clientHomeInProgress => 'În desfășurare';

  @override
  String get clientContinue => 'Continuă';

  @override
  String clientSetsProgress(int done, int total) {
    return '$done/$total seturi';
  }

  @override
  String get clientToday => 'Azi';

  @override
  String get clientMissed => 'Ratat';

  @override
  String get clientStart => 'Începe';

  @override
  String get clientDoItNow => 'Fă-l acum';

  @override
  String get clientSkip => 'Omite';

  @override
  String get clientView => 'Vezi';

  @override
  String get clientNothingToday => 'Niciun antrenament azi. Odihnește-te!';

  @override
  String get clientNotActiveBanner =>
      'Colaborarea cu coach-ul este pusă pe pauză sau încheiată, deci antrenamentele sunt doar pentru vizualizare.';

  @override
  String get clientUpcoming => 'Viitoare';

  @override
  String get clientHistory => 'Istoric';

  @override
  String get clientSkipTitle => 'Omiți acest antrenament?';

  @override
  String get clientSkipReason => 'Motiv (opțional)';

  @override
  String get workoutStatusMissed => 'Ratat';

  @override
  String get clientFinish => 'Finalizează';

  @override
  String get clientCancelWorkout => 'Anulează antrenamentul';

  @override
  String clientRest(int seconds) {
    return 'Pauză $seconds s';
  }

  @override
  String clientLastTime(String sets) {
    return 'Data trecută: $sets';
  }

  @override
  String get clientEffort => 'Cât de greu a fost? (1–10)';

  @override
  String get clientRating => 'Evaluează antrenamentul';

  @override
  String get clientComment => 'Notă pentru coach (opțional)';

  @override
  String get clientFinishNoSets =>
      'Nu ai bifat niciun set. Vrei să omiți antrenamentul?';

  @override
  String get clientRate => 'Evaluează';

  @override
  String get resultsNotDone => 'Neefectuat';

  @override
  String get resultsSkipReason => 'Motivul omiterii';

  @override
  String get resultsNote => 'Nota clientului';

  @override
  String resultsEffort(int value) {
    return 'Efort $value/10';
  }

  @override
  String get clientFutureWorkout =>
      'Poți începe acest antrenament în ziua lui.';

  @override
  String get myFoodsTitle => 'Alimentele mele';

  @override
  String get foodNew => 'Aliment nou';

  @override
  String get foodEdit => 'Editează alimentul';

  @override
  String get foodName => 'Nume';

  @override
  String get foodPer100g => 'la 100 g';

  @override
  String get foodKcal => 'Calorii (kcal)';

  @override
  String get foodProtein => 'Proteine (g)';

  @override
  String get foodCarbs => 'Carbohidrați (g)';

  @override
  String get foodFat => 'Grăsimi (g)';

  @override
  String get foodFibre => 'Fibre (g, opțional)';

  @override
  String get foodPortion => 'Porție (opțional)';

  @override
  String get foodPortionName => 'Nume';

  @override
  String get foodPortionHint => 'ex. baton, ou, felie';

  @override
  String get foodPortionGrams => 'Grame';

  @override
  String get foodDelete => 'Șterge alimentul';

  @override
  String foodDeleteConfirm(String name) {
    return 'Ștergi $name?';
  }

  @override
  String get foodOwnerCoach => 'Coach';

  @override
  String get foodOwnerClient => 'Client';

  @override
  String get foodOwnerLibrary => 'Bibliotecă';

  @override
  String get foodScopeAll => 'Toate';

  @override
  String get foodScopeMine => 'Ale mele';

  @override
  String get foodScopeLibrary => 'Bibliotecă';

  @override
  String get foodCopyToMine => 'Copiază în alimentele mele';

  @override
  String get foodCopied => 'Copiat în alimentele tale';

  @override
  String get foodSearch => 'Caută alimente';

  @override
  String get foodPickerTitle => 'Alege un aliment';

  @override
  String get foodsEmpty =>
      'Niciun aliment încă. Adaugă alimentele pe care le folosești cel mai des.';

  @override
  String get foodsNoMatch => 'Niciun aliment nu se potrivește căutării.';

  @override
  String get macroP => 'P';

  @override
  String get macroC => 'C';

  @override
  String get macroF => 'G';

  @override
  String get macroFib => 'Fib';

  @override
  String get error_FOOD_NOT_FOUND => 'Alimentul nu a fost găsit.';

  @override
  String get error_FOOD_IN_USE =>
      'Alimentul este folosit într-un plan alimentar, deci nu poate fi șters.';

  @override
  String get error_MACROS_OVER_100 =>
      'Proteinele, carbohidrații și grăsimile nu pot depăși împreună 100 g la 100 g.';

  @override
  String get recipeNew => 'Rețetă nouă';

  @override
  String get recipePickerTitle => 'Alege o rețetă';

  @override
  String get recipeSearch => 'Caută rețete';

  @override
  String get recipeShared => 'Partajată';

  @override
  String recipeServingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de porții',
      few: '$count porții',
      one: '1 porție',
    );
    return '$_temp0';
  }

  @override
  String recipeKcalPerServing(String kcal) {
    return '$kcal kcal pe porție';
  }

  @override
  String get recipeDelete => 'Șterge rețeta';

  @override
  String recipeDeleteConfirm(String title) {
    return 'Ștergi $title?';
  }

  @override
  String get recipesEmpty =>
      'Nicio rețetă încă. Creează una din alimentele tale și din bibliotecă.';

  @override
  String get recipesNoMatch => 'Nicio rețetă nu se potrivește căutării.';

  @override
  String get recipesLoadError => 'Nu am putut încărca rețetele.';

  @override
  String get error_RECIPE_NOT_FOUND => 'Rețeta nu a fost găsită.';

  @override
  String get error_FOOD_NOT_ALLOWED =>
      'Acest aliment nu poate fi folosit aici.';

  @override
  String get error_ONE_AMOUNT => 'Introdu fie grame, fie porții, nu ambele.';

  @override
  String get error_NO_PORTION =>
      'Acest aliment nu are o porție; introdu gramele.';

  @override
  String get recipeEdit => 'Editează rețeta';

  @override
  String get recipeTitle => 'Titlu';

  @override
  String get recipeServings => 'Număr de porții';

  @override
  String get recipePrepMinutes => 'Pregătire (min)';

  @override
  String get recipeCookMinutes => 'Gătire (min)';

  @override
  String get recipeDescription => 'Descriere (opțional)';

  @override
  String get recipeInstructions => 'Instrucțiuni (opțional)';

  @override
  String get recipeSharedSwitch => 'Vizibilă clienților mei';

  @override
  String get recipeIngredients => 'Ingrediente';

  @override
  String get recipeAddIngredient => 'Adaugă ingredient';

  @override
  String get recipePerServing => 'Pe porție';

  @override
  String get recipeTotalsOnSave => 'Valorile se calculează la salvare.';

  @override
  String get recipeFoodDeleted => 'Aliment șters';

  @override
  String get recipeSaved => 'Rețetă salvată';

  @override
  String get recipeRemoveIngredient => 'Scoate ingredientul';

  @override
  String get recipeMoveUp => 'Mută mai sus';

  @override
  String get recipeMoveDown => 'Mută mai jos';

  @override
  String get recipeNoIngredients => 'Adaugă cel puțin un ingredient.';

  @override
  String get recipeBackToList => 'Înapoi la rețete';

  @override
  String get nutritionTabMealPlans => 'Planuri alimentare';

  @override
  String get mealPlanNew => 'Plan alimentar nou';

  @override
  String get mealPlanSearch => 'Caută planuri alimentare';

  @override
  String get mealPlanName => 'Nume';

  @override
  String get mealPlanDescription => 'Descriere (opțional)';

  @override
  String get mealPlanCycleDays => 'Lungimea ciclului';

  @override
  String mealPlanDaysCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de zile',
      few: '$count zile',
      one: '1 zi',
    );
    return '$_temp0';
  }

  @override
  String get mealPlanDuplicate => 'Duplică';

  @override
  String get mealPlanDuplicated => 'Copie creată';

  @override
  String get mealPlanDelete => 'Șterge planul';

  @override
  String mealPlanDeleteConfirm(String name) {
    return 'Ștergi $name?';
  }

  @override
  String get mealPlansEmpty =>
      'Niciun plan alimentar încă. Creează un șablon și atribuie-l ulterior clienților.';

  @override
  String get mealPlansNoMatch =>
      'Niciun plan alimentar nu se potrivește căutării.';

  @override
  String get mealPlansLoadError =>
      'Planurile alimentare nu s-au putut încărca.';

  @override
  String get mealTypeBreakfast => 'Mic dejun';

  @override
  String get mealTypeLunch => 'Prânz';

  @override
  String get mealTypeDinner => 'Cină';

  @override
  String get mealTypeSnack => 'Gustare';

  @override
  String get error_MEAL_PLAN_NOT_FOUND => 'Planul alimentar nu a fost găsit.';

  @override
  String get error_MEAL_PLAN_MAX_DAYS =>
      'Un plan alimentar poate avea cel mult 14 zile.';

  @override
  String get error_MEAL_PLAN_LAST_DAY =>
      'Un plan alimentar trebuie să aibă cel puțin o zi.';

  @override
  String get error_RECIPE_NOT_ALLOWED =>
      'Această rețetă nu poate fi folosită aici.';

  @override
  String get error_NOT_ALLOWED => 'Acest câmp nu este permis aici.';

  @override
  String get error_MEAL_PLAN_OVERLAP =>
      'Clientul are deja un plan alimentar în unele dintre aceste zile.';

  @override
  String get error_MEAL_DAY_NOT_FOUND =>
      'Nu există plan alimentar pentru această zi.';

  @override
  String get error_PLAN_STARTED =>
      'Planul a început deja. Încheie-l în loc să-l ștergi.';

  @override
  String get error_PLAN_NOT_STARTED =>
      'Planul nu a început încă. Șterge-l în loc să-l închei.';

  @override
  String mealPlanDayLabel(int n) {
    return 'Ziua $n';
  }

  @override
  String get mealPlanAddDay => 'Adaugă o zi';

  @override
  String get mealPlanEditDay => 'Editează ziua';

  @override
  String get mealPlanDuplicateDay => 'Duplică ziua';

  @override
  String get mealPlanDeleteDay => 'Șterge ziua';

  @override
  String mealPlanDeleteDayConfirm(int n) {
    return 'Ștergi ziua $n? Zilele următoare se mută cu o poziție.';
  }

  @override
  String get mealPlanDayEmpty => 'Nicio masă încă.';

  @override
  String get mealPlanDayTotal => 'Total zi';

  @override
  String get mealPlanEditDetails => 'Editează detaliile';

  @override
  String mealItemServings(String count) {
    return '$count porții';
  }

  @override
  String get mealItemRecipe => 'Rețetă';

  @override
  String get mealItemRecipeDeleted => 'Rețetă ștearsă';

  @override
  String get mealAssignStart => 'Data de început';

  @override
  String get mealAssignLength => 'Durată (zile)';

  @override
  String get mealAssignLengthInvalid =>
      'Introdu un număr întreg între 1 și 90.';

  @override
  String mealAssigned(String client) {
    return 'Atribuit lui $client';
  }

  @override
  String get mealAssignedView => 'Vezi';

  @override
  String get mealPlanBackToList => 'Înapoi la planurile alimentare';

  @override
  String get mealItemServingsOne => '1 porție';

  @override
  String mealDayEditorTitle(int n, String plan) {
    return 'Ziua $n · $plan';
  }

  @override
  String get mealDayNotes => 'Note (opțional)';

  @override
  String get mealAdd => 'Adaugă o masă';

  @override
  String get mealRemove => 'Scoate masa';

  @override
  String get mealType => 'Masa';

  @override
  String get mealName => 'Nume (opțional)';

  @override
  String get mealTime => 'Ora (HH:mm)';

  @override
  String get mealTimeInvalid => 'Folosește HH:mm, ex. 08:30';

  @override
  String get mealAddFood => 'Adaugă aliment';

  @override
  String get mealAddRecipe => 'Adaugă rețetă';

  @override
  String get mealItemRemove => 'Scoate';

  @override
  String get mealItemServingsField => 'Porții';

  @override
  String get mealDaySaved => 'Zi salvată';

  @override
  String get mealDayTotalsOnSave => 'Valorile se calculează la salvare.';

  @override
  String get mealDayBackToPlan => 'Înapoi la plan';

  @override
  String get mealDayNone => 'Nicio masă planificată pentru această zi';

  @override
  String get mealWeekPrevious => 'Săptămâna anterioară';

  @override
  String get mealWeekNext => 'Săptămâna următoare';

  @override
  String get mealWeekPickDate => 'Alege o dată';

  @override
  String get mealMacroProtein => 'Proteine';

  @override
  String get mealMacroCarbs => 'Carbohidrați';

  @override
  String get mealMacroFat => 'Grăsimi';

  @override
  String get mealMacroFibre => 'Fibre';

  @override
  String get mealMacroProteinShort => 'Prot.';

  @override
  String get mealMacroCarbsShort => 'Carb.';

  @override
  String get mealMacroFatShort => 'Grăsimi';

  @override
  String get clientMealPlansTitle => 'Planuri alimentare';

  @override
  String get clientMealPlansEmpty =>
      'Niciun plan alimentar încă. Atribuie unul din Nutriție > Planuri alimentare.';

  @override
  String get clientMealPlansViewDays => 'Vezi zilele';

  @override
  String clientMealPlanDates(String from, String to) {
    return '$from – $to';
  }

  @override
  String get clientMealPlanUpcoming => 'Urmează';

  @override
  String get clientMealPlanActive => 'Activ';

  @override
  String get clientMealPlanEnded => 'Încheiat';

  @override
  String get clientMealPlanEndedSnack => 'Plan încheiat';

  @override
  String get clientMealPlanDeletedSnack => 'Plan șters';

  @override
  String get clientMealPlanEnd => 'Încheie';

  @override
  String get clientMealPlanDelete => 'Șterge';

  @override
  String clientMealPlanEndConfirm(String name) {
    return 'Încheii „$name” azi? Zilele de după azi sunt eliminate.';
  }

  @override
  String clientMealPlanDeleteConfirm(String name) {
    return 'Ștergi „$name”? Nu a început, deci clientul nu pierde nimic.';
  }

  @override
  String coachClientMealsTitle(String name) {
    return 'Mese · $name';
  }

  @override
  String get coachClientMealsBack => 'Înapoi la client';

  @override
  String get error_DAY_LOCKED => 'Această zi nu mai poate fi modificată.';

  @override
  String get error_MEAL_ITEM_NOT_FOUND => 'Acest element nu mai există.';

  @override
  String get error_MEAL_NOT_FOUND => 'Această masă nu mai există.';

  @override
  String get error_DAY_NOT_LOGGABLE => 'Această zi nu mai poate fi completată.';

  @override
  String get error_DIARY_DAY_FULL => 'Ziua are deja 60 de extra.';

  @override
  String get error_DIARY_ENTRY_LOCKED =>
      'Alimentul sau rețeta nu mai e disponibilă, deci cantitatea nu se mai poate schimba.';

  @override
  String get error_DIARY_ENTRY_NOT_FOUND => 'Această intrare nu mai există.';

  @override
  String get error_MEAL_ITEM_PLANNED =>
      'Face parte din plan. Scoate-l în loc să-l ștergi.';

  @override
  String get error_ONE_FIELD => 'Modifică o singură valoare odată.';

  @override
  String get mealChangeAddedByClient => 'Adăugat de client';

  @override
  String get mealChangeAddedByYou => 'Adăugat de tine';

  @override
  String get mealChangeRemovedByClient => 'Scos de client';

  @override
  String get mealChangeRemoved => 'Scos';

  @override
  String get mealDayLocked => 'Această zi nu mai poate fi modificată.';

  @override
  String get addToMealTitle => 'Adaugă la masă';

  @override
  String get mealCardAddItem => 'Adaugă aliment sau rețetă';

  @override
  String get mealSheetRemoveFromMeal => 'Scoate din masă';

  @override
  String get mealSheetPutBack => 'Pune la loc';

  @override
  String get mealSheetDelete => 'Șterge';

  @override
  String get mealSheetDeleteTitle => 'Ștergi acest element?';

  @override
  String mealSheetDeleteBody(String name) {
    return '\"$name\" va fi șters din masă.';
  }

  @override
  String get mealSheetAddIngredient => '+ Ingredient';

  @override
  String get mealSheetIncludeIngredient => 'Include acest ingredient';

  @override
  String mealSheetAmountTitle(String food) {
    return 'Cantitatea de $food';
  }

  @override
  String get mealSheetAdd => 'Adaugă';

  @override
  String get mealDetailsEditTitle => 'Editează masa';

  @override
  String get mealDeleteTitle => 'Ștergi masa?';

  @override
  String mealDeleteBody(String meal) {
    return '$meal și alimentele ei vor fi scoase din această zi.';
  }

  @override
  String get error_PROFILE_REQUIRED =>
      'Completează mai întâi profilul clientului (data nașterii, sexul, înălțimea, activitatea).';

  @override
  String get error_WEIGHT_REQUIRED =>
      'Adaugă mai întâi o măsurătoare cu greutatea clientului.';

  @override
  String get error_BODY_FAT_REQUIRED =>
      'Această formulă are nevoie de procentul de grăsime. Adaugă-l într-o măsurătoare sau alege altă formulă.';

  @override
  String get error_MACROS_EXCEED_KCAL =>
      'Proteinele și grăsimile depășesc deja aceste kcal. Scade-le sau mărește caloriile.';

  @override
  String get nutritionTargetTitle => 'Țintă nutrițională';

  @override
  String get nutritionTargetEmpty => 'Nu există încă o țintă nutrițională.';

  @override
  String nutritionTargetKcal(int kcal) {
    return '$kcal kcal';
  }

  @override
  String nutritionTargetMacros(String protein, String carbs, String fat) {
    return 'P $protein g · C $carbs g · G $fat g';
  }

  @override
  String nutritionTargetSince(String date) {
    return 'din $date';
  }

  @override
  String nutritionTargetRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get nutritionTargetCalculated => 'Calculată';

  @override
  String get nutritionTargetManual => 'Setată manual';

  @override
  String get nutritionTargetCalculate => 'Calculează';

  @override
  String get nutritionTargetSetManually => 'Setează manual';

  @override
  String get nutritionTargetHistory => 'Istoric';

  @override
  String get nutritionTargetShowAll => 'Arată tot';

  @override
  String get nutritionTargetCalculatorTitle => 'Calculează ținta nutrițională';

  @override
  String get nutritionTargetManualTitle => 'Setează ținta manual';

  @override
  String nutritionTargetFormula(String name) {
    return 'Formula: $name';
  }

  @override
  String nutritionTargetInputWeight(String kg, String date) {
    return 'Greutate: $kg kg ($date)';
  }

  @override
  String nutritionTargetInputBodyFat(String pct, String date) {
    return 'Grăsime corporală: $pct % ($date)';
  }

  @override
  String nutritionTargetInputHeight(String cm) {
    return 'Înălțime: $cm cm';
  }

  @override
  String nutritionTargetInputAge(int years) {
    return 'Vârstă: $years';
  }

  @override
  String nutritionTargetInputSex(String sex) {
    return 'Sex: $sex';
  }

  @override
  String nutritionTargetInputActivity(String level) {
    return 'Activitate: $level';
  }

  @override
  String get nutritionTargetAdjustmentPct => 'Ajustare (%)';

  @override
  String get nutritionTargetProteinPerKg => 'Proteine (g/kg)';

  @override
  String get nutritionTargetFatPerKg => 'Grăsimi (g/kg)';

  @override
  String get nutritionTargetBmr => 'RMB';

  @override
  String get nutritionTargetTdee => 'Consum zilnic total';

  @override
  String get nutritionTargetAdjustment => 'Ajustare';

  @override
  String get nutritionTargetResult => 'Țintă';

  @override
  String get nutritionTargetFinal => 'Ținta finală';

  @override
  String get nutritionTargetKcalField => 'Calorii (kcal)';

  @override
  String get nutritionTargetSavedAsManual => 'Se salvează ca setată manual';

  @override
  String get nutritionTargetResetToCalculated => 'Revino la valorile calculate';

  @override
  String get nutritionTargetHintProfile => 'Modific-o în profilul clientului';

  @override
  String get nutritionTargetHintProgress => 'Adaugă o măsurătoare în Progres';

  @override
  String get diaryBreakfast => 'Mic dejun';

  @override
  String get diaryLunch => 'Prânz';

  @override
  String get diaryDinner => 'Cină';

  @override
  String get diarySnack => 'Gustare';

  @override
  String get diaryAdd => 'Adaugă';

  @override
  String get diaryChangeAmount => 'Schimbă cantitatea';

  @override
  String get diaryMoveTo => 'Mută la…';

  @override
  String get diaryDelete => 'Șterge';

  @override
  String diaryPlanned(int kcal) {
    return 'Planificat $kcal kcal';
  }

  @override
  String get diaryLocked => 'Această zi nu mai poate fi modificată';

  @override
  String get diaryFuture => 'Poți completa ziua când începe';

  @override
  String get diaryNote => 'Nota zilei';

  @override
  String get diaryEaten => 'Mâncat';

  @override
  String get diaryTickNeedsCoach => 'Bifarea meselor cere un coach activ';

  @override
  String diaryServings(num n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count porții de rețetă',
      one: '$count porție de rețetă',
    );
    return '$_temp0';
  }

  @override
  String diaryPortions(num n, String count, String grams) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count porții',
      one: '$count porție',
    );
    return '$_temp0 · $grams g';
  }

  @override
  String get diaryPortionUnit => 'porții';

  @override
  String get snackSuccess => 'Succes';

  @override
  String get snackError => 'Eroare';

  @override
  String get snackInfo => 'Informație';

  @override
  String get overviewTitle => 'Prezentare generală';

  @override
  String overviewWeekOf(String range) {
    return 'Săptămâna $range';
  }

  @override
  String get overviewCalories => 'Calorii';

  @override
  String overviewKcalLeft(String n) {
    return '$n rămase';
  }

  @override
  String overviewKcalOver(String n) {
    return '$n peste';
  }

  @override
  String get overviewNoTarget => 'Fără țintă setată';

  @override
  String get overviewMacros => 'Macronutrienți';

  @override
  String get overviewWorkoutsWeek => 'Antrenamente în această săptămână';

  @override
  String overviewNext(String name, String day) {
    return 'Urmează: $name · $day';
  }

  @override
  String get overviewNonePlanned => 'Niciunul planificat';

  @override
  String get overviewWeight => 'Greutate';

  @override
  String get overviewNoWeighIns => 'Nicio cântărire încă';

  @override
  String overviewWeightChange(String change, String date) {
    return '$change kg din $date';
  }

  @override
  String get overviewMeals => 'Mese';

  @override
  String overviewExtras(int count, String kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de alimente',
      few: '$count alimente',
      one: '1 aliment',
    );
    return 'Extra · $_temp0 · $kcal kcal';
  }

  @override
  String get overviewNothingLogged => 'Nimic înregistrat';

  @override
  String get overviewOpenDay => 'Deschide ziua';

  @override
  String get overviewWorkout => 'Antrenament';

  @override
  String get overviewRestDay => 'Zi de odihnă';

  @override
  String overviewMoreItems(int n) {
    return '+$n în plus';
  }

  @override
  String overviewSetsReps(int sets, int reps) {
    return '$sets × $reps';
  }

  @override
  String overviewSets(int sets) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets de serii',
      few: '$sets serii',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String get overviewLoadError => 'Nu am putut încărca prezentarea generală';

  @override
  String get overviewThisWeek => 'Această săptămână';

  @override
  String get overviewPreviousWeek => 'Săptămâna anterioară';

  @override
  String get overviewNextWeek => 'Săptămâna următoare';

  @override
  String get dashboardTitle => 'Panou';

  @override
  String get dashboardRefresh => 'Reîmprospătează';

  @override
  String get dashboardClientsTile => 'Clienți';

  @override
  String dashboardClientsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de activi',
      few: '$count activi',
      one: '1 activ',
    );
    return '$_temp0';
  }

  @override
  String dashboardClientsPaused(int count) {
    return '$count în pauză';
  }

  @override
  String dashboardClientsInvited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de invitați',
      few: '$count invitați',
      one: '1 invitat',
    );
    return '$_temp0';
  }

  @override
  String get dashboardInvitationUnnamed => 'Invitație';

  @override
  String get dashboardWorkoutsTile => 'Antrenamente în această săptămână';

  @override
  String dashboardOfTotal(int done, int total) {
    return '$done din $total';
  }

  @override
  String get dashboardFoodTile => 'Alimentație înregistrată azi';

  @override
  String get dashboardAttentionTile => 'Necesită atenție';

  @override
  String get dashboardNeedsAttention => 'Necesită atenție';

  @override
  String get dashboardToday => 'Azi';

  @override
  String get dashboardAllClear => 'Toți sunt pe drumul cel bun';

  @override
  String get dashboardEmptyTitle => 'Adaugă primul client';

  @override
  String get dashboardEmptyAction => 'Mergi la clienți';

  @override
  String dashboardReasonMissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de antrenamente ratate',
      few: '$count antrenamente ratate',
      one: '1 antrenament ratat',
    );
    return '$_temp0';
  }

  @override
  String dashboardReasonNoFood(int days) {
    return 'Nicio masă înregistrată de $days+ zile';
  }

  @override
  String dashboardReasonOffTarget(int count, int days) {
    return 'În țintă $count din $days zile';
  }

  @override
  String get dashboardReasonNothingScheduled =>
      'Nimic programat în această săptămână';

  @override
  String get dashboardReasonInvitationExpired => 'Invitația a expirat';

  @override
  String get dashboardStatusToDo => 'De făcut';

  @override
  String get reviewsCardTitle => 'Review-uri săptămânale';

  @override
  String get reviewsClientCardTitle => 'Review-ul coach-ului';

  @override
  String get reviewsEmpty => 'Încă nu există review-uri';

  @override
  String get reviewsWrite => 'Scrie review';

  @override
  String get reviewsSeeAll => 'Vezi tot';

  @override
  String get reviewsLoadMore => 'Încarcă mai multe';

  @override
  String get reviewsWeek => 'Săptămâna';

  @override
  String get reviewsReviewed => 'are review';

  @override
  String get reviewsRating => 'Notă';

  @override
  String get reviewsMessage => 'Mesaj';

  @override
  String get reviewsEditTitle => 'Editează review-ul';

  @override
  String get reviewsNewTitle => 'Review săptămânal';

  @override
  String get reviewsDelete => 'Ștergi review-ul?';

  @override
  String reviewsByCoach(String name) {
    return 'De la $name';
  }

  @override
  String reviewsStars(int n) {
    return '$n din 5';
  }

  @override
  String get reviewsExistsNotice =>
      'Săptămâna are deja review-ul tău; acum îl editezi.';

  @override
  String get error_WEEK_NOT_MONDAY =>
      'Săptămâna trebuie să înceapă într-o zi de luni.';

  @override
  String get error_WEEK_IN_FUTURE => 'Această săptămână nu a început încă.';

  @override
  String get error_WEEK_BEFORE_RELATIONSHIP =>
      'Această săptămână este înainte de începutul colaborării cu acest client.';

  @override
  String get error_WEEKLY_REVIEW_NOT_FOUND => 'Review-ul nu a fost găsit.';

  @override
  String get reviewsDeleteAction => 'Șterge';

  @override
  String get nutritionFeedbackTitle => 'Feedback-ul coach-ului';

  @override
  String get nutritionVerdictOnTrack => 'Pe drumul bun';

  @override
  String get nutritionVerdictPartly => 'Parțial';

  @override
  String get nutritionVerdictOffTrack => 'În afara planului';

  @override
  String get nutritionFeedbackNoteHint => 'Adaugă o notă (opțional)';

  @override
  String get nutritionFeedbackSave => 'Salvează feedback-ul';

  @override
  String get nutritionFeedbackEdit => 'Editează';

  @override
  String get nutritionFeedbackDeleteTitle => 'Ștergi feedback-ul?';

  @override
  String get error_DAY_IN_FUTURE => 'Ziua aceasta nu a venit încă.';

  @override
  String get error_DAY_BEFORE_RELATIONSHIP =>
      'Ziua aceasta este înainte de începutul colaborării cu acest client.';

  @override
  String get error_NUTRITION_DAY_REVIEW_NOT_FOUND =>
      'Feedback-ul nu a fost găsit.';

  @override
  String get chatLoadOlder => 'Mesaje mai vechi';

  @override
  String get chatSeen => 'Văzut';

  @override
  String get chatToday => 'Azi';

  @override
  String get chatYesterday => 'Ieri';

  @override
  String get chatComposerHint => 'Scrie un mesaj';

  @override
  String get chatSend => 'Trimite';

  @override
  String get chatEnded => 'Această conversație s-a încheiat.';

  @override
  String get chatPaused => 'În pauză';

  @override
  String get chatEndedBadge => 'Încheiată';

  @override
  String get chatReconnecting => 'Se reconectează…';

  @override
  String get chatEmptyThread => 'Niciun mesaj încă. Spune salut!';

  @override
  String get error_CONVERSATION_NOT_FOUND => 'Conversația nu a fost găsită.';

  @override
  String get error_CONVERSATION_ENDED => 'Această conversație s-a încheiat.';

  @override
  String get error_MESSAGE_NOT_FOUND => 'Mesajul nu a fost găsit.';

  @override
  String get messagesTitle => 'Mesaje';

  @override
  String get messagesEmptyCoach => 'Nicio conversație încă.';

  @override
  String get messagesYouPrefix => 'Tu: ';

  @override
  String get messagesSelectHint => 'Alege o conversație';

  @override
  String get clientMessageButton => 'Mesaj';

  @override
  String messagesUnreadBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de mesaje necitite',
      few: '$count mesaje necitite',
      one: '$count mesaj necitit',
    );
    return '$_temp0';
  }

  @override
  String get messagesPastLink => 'Conversații anterioare';

  @override
  String messagesEndedOn(String date) {
    return 'Încheiată pe $date';
  }

  @override
  String get messagesEmptyClient => 'Nu ai încă un coach căruia să-i scrii.';

  @override
  String get deleteAccountTitle => 'Șterge contul';

  @override
  String get deleteAccountIntro =>
      'Șterge definitiv contul și toate datele tale.';

  @override
  String get deleteAccountListIntro => 'Se șterg:';

  @override
  String get deleteAccountListItems =>
      'profilul și notele de sănătate\nmăsurătorile\nantrenamentele și planurile\nplanurile alimentare și jurnalul\nreview-urile de la coach\nconversația cu coach-ul, care dispare și pentru el';

  @override
  String get deleteAccountIrreversible => 'Acțiunea nu poate fi anulată.';

  @override
  String get deleteAccountConfirmCheckbox =>
      'Înțeleg că acțiunea nu poate fi anulată';

  @override
  String get deleteAccountPasswordLabel => 'Parola ta';

  @override
  String get deleteAccountConfirmButton => 'Șterge definitiv';

  @override
  String get accountDeletedNotice =>
      'Contul și toate datele tale au fost șterse.';

  @override
  String get error_INVALID_CURRENT_PASSWORD => 'Parola actuală este incorectă.';

  @override
  String get error_ACCOUNT_DELETION_NOT_ALLOWED =>
      'Deocamdată se pot șterge doar conturile de client.';

  @override
  String get notificationsTitle => 'Notificări';

  @override
  String get notificationsOpen => 'Notificări';

  @override
  String notificationsUnreadBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notificări necitite',
      one: '$count notificare necitită',
    );
    return '$_temp0';
  }

  @override
  String get notificationsMarkAllRead => 'Marchează toate ca citite';

  @override
  String get notificationsLoadMore => 'Încarcă mai multe';

  @override
  String get notificationsEmpty => 'Nicio notificare deocamdată';

  @override
  String get notificationUnavailable => 'Acest element nu mai este disponibil';

  @override
  String notificationWorkoutCompleted(String name, String workout) {
    return '$name a finalizat $workout';
  }

  @override
  String notificationWorkoutCompletedStars(
    String name,
    String workout,
    int stars,
  ) {
    return '$name a finalizat $workout · $stars★';
  }

  @override
  String notificationWorkoutSkipped(String name, String workout) {
    return '$name a omis $workout';
  }

  @override
  String notificationRecipeCustomized(String name, String date) {
    return '$name a modificat o rețetă din mesele din $date';
  }

  @override
  String notificationWorkoutBooked(String name, String workout, String date) {
    return '$name a programat $workout pe $date';
  }

  @override
  String notificationWorkoutPlanAssigned(
    String name,
    String plan,
    String date,
  ) {
    return '$name ți-a atribuit planul $plan, din $date';
  }

  @override
  String notificationMealPlanAssigned(String name, String plan, String date) {
    return '$name ți-a atribuit planul alimentar $plan, din $date';
  }

  @override
  String notificationWeeklyReviewPosted(String name, String date) {
    return '$name ți-a scris review-ul pentru săptămâna din $date';
  }

  @override
  String notificationNutritionDayReviewed(String name, String date) {
    return '$name ți-a dat feedback pe mesele din $date';
  }

  @override
  String notificationTaskAssigned(String name, String title) {
    return '$name ți-a dat o sarcină: $title';
  }

  @override
  String notificationTaskCompleted(String name, String title) {
    return '$name a finalizat $title';
  }

  @override
  String get timeJustNow => 'Acum';

  @override
  String timeMinutesAgo(int count) {
    return 'acum $count min';
  }

  @override
  String timeHoursAgo(int count) {
    return 'acum $count h';
  }

  @override
  String get tasksTitle => 'Sarcini';

  @override
  String get tasksOpen => 'Deschise';

  @override
  String get tasksHistory => 'Istoric';

  @override
  String get tasksAdd => 'Adaugă o sarcină';

  @override
  String tasksSeeAll(int count) {
    return 'Vezi toate ($count)';
  }

  @override
  String get tasksEmptyOpen => 'Nicio sarcină deschisă';

  @override
  String get tasksEmptyHistory => 'Nimic deocamdată';

  @override
  String get tasksLoadMore => 'Încarcă mai multe';

  @override
  String taskDue(String date) {
    return 'Termen $date';
  }

  @override
  String get taskOverdue => 'Întârziată';

  @override
  String taskDoneOn(String date) {
    return 'Finalizată pe $date';
  }

  @override
  String get taskCancelled => 'Anulată';

  @override
  String taskCancelledBy(String name) {
    return 'Anulată de $name';
  }

  @override
  String taskFromCoach(String name) {
    return 'De la $name';
  }

  @override
  String get taskMarkedDone => 'Marcată ca finalizată';

  @override
  String get taskUndo => 'Anulează';

  @override
  String get taskReadOnlyNote =>
      'Poți bifa sarcinile cât timp relația cu coach-ul este activă.';

  @override
  String get tasksPausedBanner =>
      'Relația cu acest client este în pauză; sarcinile pot fi doar citite.';

  @override
  String get taskDialogNewTitle => 'Sarcină nouă';

  @override
  String get taskDialogEditTitle => 'Editează sarcina';

  @override
  String get taskFieldTitle => 'Titlu';

  @override
  String get taskFieldDescription => 'Descriere (opțional)';

  @override
  String get taskFieldDue => 'Termen (opțional)';

  @override
  String get taskCancelAction => 'Anulează sarcina';

  @override
  String get taskCancelConfirm =>
      'Anulezi sarcina? Clientul o va vedea ca anulată.';

  @override
  String get taskCancelConfirmYes => 'Anulează sarcina';

  @override
  String get taskCancelConfirmNo => 'Păstrează';

  @override
  String get error_TOO_MANY_OPEN_TASKS =>
      'Clientul are deja 50 de sarcini deschise.';

  @override
  String get error_TASK_NOT_OPEN => 'Sarcina nu mai este deschisă.';

  @override
  String get error_DUE_DATE_IN_PAST => 'Termenul nu poate fi în trecut.';

  @override
  String get adminOverview => 'Prezentare generală';

  @override
  String get adminCoaches => 'Coachi';

  @override
  String get adminClients => 'Clienți';

  @override
  String get adminSignups7 => 'Noi în ultimele 7 zile';

  @override
  String get adminSignups30 => 'Noi în ultimele 30 de zile';

  @override
  String get adminPending => 'Email neconfirmat';

  @override
  String get adminSuspended => 'Suspendate';

  @override
  String get adminSignupTitle => 'Înregistrarea coachilor';

  @override
  String get adminSignupBody =>
      'Când e oprită, nimeni nu poate crea un cont nou de coach. Clienții se pot înscrie în continuare pe bază de invitație.';

  @override
  String get adminSignupOffConfirm => 'Oprești înregistrarea coachilor?';

  @override
  String get adminSignupOnConfirm =>
      'Pornești înregistrarea coachilor? Oricine va putea crea un cont de coach.';

  @override
  String get adminSignupOffAction => 'Oprește înregistrarea';

  @override
  String get adminSignupOnAction => 'Pornește înregistrarea';

  @override
  String get error_USER_NOT_FOUND => 'Acest cont nu mai există.';

  @override
  String get error_USER_NOT_PENDING =>
      'Adresa de email este deja confirmată sau contul este suspendat.';

  @override
  String get error_TWO_FACTOR_REQUIRED =>
      'Introdu codul din aplicația de autentificare.';

  @override
  String get error_INVALID_TWO_FACTOR_CODE =>
      'Codul este greșit sau a fost deja folosit.';

  @override
  String get error_TWO_FACTOR_ALREADY_ON =>
      'Autentificarea în doi pași este deja pornită.';

  @override
  String get error_TWO_FACTOR_NOT_STARTED =>
      'Reia pornirea autentificării în doi pași.';

  @override
  String get error_TWO_FACTOR_OFF => 'Autentificarea în doi pași este oprită.';

  @override
  String get adminStatusPending => 'Email neconfirmat';

  @override
  String get adminStatusActive => 'Activ';

  @override
  String get adminStatusSuspended => 'Suspendat';

  @override
  String get adminSignedUp => 'Înregistrat';

  @override
  String get adminLastActive => 'Ultima activitate';

  @override
  String get adminNoCoach => 'Fără coach';

  @override
  String get adminCurrentCoach => 'Coach actual';

  @override
  String get adminRole => 'Rol';

  @override
  String get adminLanguage => 'Limba';

  @override
  String get adminLanguageRo => 'Română';

  @override
  String get adminLanguageEn => 'Engleză';

  @override
  String get adminNotConfirmed => 'Neconfirmat';

  @override
  String get adminCoachesEmpty => 'Încă nu există coachi';

  @override
  String get adminClientsEmpty => 'Încă nu există clienți';

  @override
  String get adminCoachesNoMatch => 'Niciun coach nu corespunde filtrelor';

  @override
  String get adminUsersLoadError => 'Nu am putut încărca conturile.';

  @override
  String get adminSuspend => 'Suspendă';

  @override
  String get adminReactivate => 'Reactivează';

  @override
  String adminSuspendTitle(String name) {
    return 'Suspenzi contul $name?';
  }

  @override
  String get adminSuspendBody =>
      'Este deconectat imediat și nu se mai poate autentifica până nu reactivezi contul. Nu se șterg date.';

  @override
  String get adminSuspendCoachBody =>
      'Este deconectat imediat și nu se mai poate autentifica până nu reactivezi contul. Clienții își păstrează conturile, planurile și istoricul, dar invitațiile coach-ului nu mai funcționează.';

  @override
  String adminReactivateTitle(String name) {
    return 'Reactivezi contul $name?';
  }

  @override
  String get adminReactivateBody => 'Se va putea autentifica din nou.';

  @override
  String get adminResend => 'Retrimite emailul de confirmare';

  @override
  String get adminResent => 'Email trimis';

  @override
  String adminDeleteTitle(String name) {
    return 'Ștergi contul $name?';
  }

  @override
  String get adminDeleteBody =>
      'Se șterg definitiv toate datele clientului: profilul și notele de sănătate, măsurătorile, antrenamentele, planurile alimentare, jurnalul și conversația. Este deconectat imediat și primește un email.';

  @override
  String get adminDeleted => 'Cont șters';

  @override
  String get twoFactorTitle => 'Autentificare în doi pași';

  @override
  String get twoFactorAppText =>
      'Introdu codul de 6 cifre din aplicația de autentificare.';

  @override
  String get twoFactorBackupText =>
      'Introdu unul dintre codurile de rezervă. Fiecare cod poate fi folosit o singură dată.';

  @override
  String get twoFactorAppLabel => 'Cod';

  @override
  String get twoFactorBackupLabel => 'Cod de rezervă';

  @override
  String get twoFactorSubmit => 'Continuă';

  @override
  String get twoFactorUseBackup => 'Folosește un cod de rezervă';

  @override
  String get twoFactorUseApp => 'Folosește aplicația de autentificare';

  @override
  String get twoFactorBack => 'Înapoi';

  @override
  String get adminSecurity => 'Securitate';

  @override
  String get adminTwoFactorReminder =>
      'Autentificarea în doi pași este oprită. Pornește-o, ca parola singură să nu fie de ajuns pentru autentificare.';

  @override
  String get adminTwoFactorReminderAction => 'Mergi la Securitate';

  @override
  String get adminTwoFactorBody =>
      'La autentificare introduci, pe lângă parolă, un cod din aplicația de autentificare de pe telefon.';

  @override
  String get adminTwoFactorOn => 'Pornită';

  @override
  String get adminTwoFactorOff => 'Oprită';

  @override
  String adminTwoFactorCodesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Au mai rămas $count de coduri de rezervă',
      few: 'Au mai rămas $count coduri de rezervă',
      one: 'A mai rămas 1 cod de rezervă',
      zero: 'Nu mai ai coduri de rezervă',
    );
    return '$_temp0';
  }

  @override
  String get adminTwoFactorNoCodes => 'Nu le ai? Creează altele noi.';

  @override
  String get adminTwoFactorFewCodes =>
      'Creează coduri de rezervă noi: fără telefon, te poți autentifica doar cu un astfel de cod.';

  @override
  String get adminTwoFactorTurnOn => 'Pornește';

  @override
  String get adminTwoFactorTurnOff => 'Oprește';

  @override
  String get adminTwoFactorNewCodes => 'Coduri de rezervă noi';

  @override
  String get adminTwoFactorSetupTitle => 'Pornește autentificarea în doi pași';

  @override
  String get adminTwoFactorSetupText =>
      'Ai nevoie de o aplicație de autentificare pe telefon, de exemplu Google Authenticator sau Microsoft Authenticator. Introdu parola ca să începi.';

  @override
  String get adminTwoFactorScanText =>
      'Scanează acest cod QR cu aplicația de autentificare.';

  @override
  String get adminTwoFactorKeyText =>
      'Nu îl poți scana? Introdu această cheie în aplicație.';

  @override
  String get adminTwoFactorCopyKey => 'Copiază cheia';

  @override
  String get adminTwoFactorSessionsText =>
      'După pornire, celelalte dispozitive sunt deconectate din cont.';

  @override
  String get adminTwoFactorCodeHint =>
      'Fiecare cod poate fi folosit o singură dată. Dacă tocmai ai folosit unul, așteaptă un cod nou.';

  @override
  String get adminTwoFactorCodesTitle => 'Salvează codurile de rezervă';

  @override
  String get adminTwoFactorCodesText =>
      'Dacă îți pierzi telefonul, te poți autentifica cu unul dintre aceste coduri. Fiecare poate fi folosit o singură dată. Nu vor mai fi afișate.';

  @override
  String get adminTwoFactorCopyCodes => 'Copiază codurile';

  @override
  String get adminTwoFactorSaved => 'Am salvat aceste coduri';

  @override
  String get adminTwoFactorClose => 'Închide';

  @override
  String get adminTwoFactorCodesNotShown =>
      'Autentificarea în doi pași este pornită, dar codurile de rezervă nu au ajuns în această fereastră. Închide-o și alege „Coduri de rezervă noi”.';

  @override
  String get adminTwoFactorNewCodesText =>
      'Codurile de rezervă actuale nu mai funcționează după ce creezi altele noi.';

  @override
  String get adminTwoFactorNewCodesAction => 'Creează coduri';

  @override
  String get adminTwoFactorNewCodesUnsure =>
      'Este posibil ca noile coduri să fi fost create fără să ajungă la tine, deci cele vechi poate nu mai funcționează. Creează-le din nou.';

  @override
  String get adminTwoFactorOffTitle => 'Oprești autentificarea în doi pași?';

  @override
  String get adminTwoFactorOffText =>
      'Te vei autentifica doar cu parola. Codurile de rezervă nu vor mai funcționa.';

  @override
  String get adminTwoFactorMayBeOn =>
      'Este posibil ca autentificarea în doi pași să fie deja pornită. Încearcă din nou sau închide fereastra și verifică pagina.';

  @override
  String get adminTwoFactorCodesNotSeen =>
      'Este posibil să nu fi văzut codurile de rezervă actuale. Creează altele noi.';

  @override
  String get adminTwoFactorCopyFailed =>
      'Nu am putut copia. Copiază textul manual.';

  @override
  String get qrCodeLabel => 'Cod QR';

  @override
  String get avatar_mini_barbell => 'Mini halteră';

  @override
  String get avatar_dumbbell_buddy => 'Ganteră prietenoasă';

  @override
  String get avatar_angry_kettlebell => 'Kettlebell furios';

  @override
  String get avatar_barrel_lifter => 'Butoiaș la haltere';

  @override
  String get avatar_happy_plate => 'Disc de greutate vesel';

  @override
  String get avatar_cool_shaker => 'Shaker cool';

  @override
  String get avatar_big_biceps => 'Biceps mare';

  @override
  String get avatar_boxing_glove => 'Mănușă de box';

  @override
  String get avatar_strong_heart => 'Inimă puternică';

  @override
  String get avatar_speedy_sneaker => 'Adidas rapid';

  @override
  String get avatar_sweat_drop => 'Strop de sudoare mândru';

  @override
  String get avatar_full_battery => 'Baterie plină';

  @override
  String get avatar_coach_whistle => 'Fluier de antrenor';

  @override
  String get avatar_stopwatch => 'Cronometru';

  @override
  String get avatar_coach_clipboard => 'Clipboard de antrenor';

  @override
  String get avatar_champion_trophy => 'Trofeu de campion';

  @override
  String get avatar_gym_gorilla => 'Gorilă la sală';

  @override
  String get avatar_coach_bear => 'Urs antrenor';

  @override
  String get avatar_pull_up_cat => 'Pisică la tracțiuni';

  @override
  String get avatar_sleepy_sloth => 'Leneș în zi de pauză';

  @override
  String get avatar_avocado_lifter => 'Avocado la haltere';

  @override
  String get avatar_power_egg => 'Ou puternic';

  @override
  String get avatar_buff_broccoli => 'Broccoli musculos';

  @override
  String get avatar_cheat_day_donut => 'Gogoașă de cheat day';

  @override
  String get accountSectionTitle => 'Cont';

  @override
  String get accountChangeAvatar => 'Schimbă avatarul';

  @override
  String get accountChangeName => 'Schimbă numele';

  @override
  String get accountChangePassword => 'Schimbă parola';

  @override
  String get accountPasswordChanged =>
      'Parola a fost schimbată. Te-am deconectat de pe celelalte dispozitive.';

  @override
  String get currentPasswordLabel => 'Parola actuală';

  @override
  String get avatarPickerTitle => 'Alege un avatar';

  @override
  String get avatarUseInitials => 'Folosește inițialele mele';

  @override
  String get coachProfileTitle => 'Profilul meu';

  @override
  String get coachOpenProfile => 'Profilul tău';

  @override
  String get accountChangeEmail => 'Schimbă emailul';

  @override
  String get accountNewEmail => 'Email nou';

  @override
  String get accountChangeEmailHint =>
      'Trimitem un link de confirmare la noua adresă. Până îl deschizi, se folosește în continuare emailul actual.';

  @override
  String accountEmailPending(String email) {
    return 'Se așteaptă confirmarea la $email';
  }

  @override
  String get accountEmailLinkSent =>
      'Am trimis un link de confirmare la noua adresă.';

  @override
  String get confirmingNewEmail => 'Se confirmă noul email…';

  @override
  String get emailChangedTitle => 'Email schimbat';

  @override
  String get emailChangedText =>
      'Noua adresă de email este activă. Autentifică-te cu ea.';

  @override
  String get emailChangedOtherAccountText =>
      'Noua adresă de email este activă. Folosește-o la următoarea autentificare în acel cont.';

  @override
  String get emailChangeFailedTitle => 'Emailul nu a fost schimbat';

  @override
  String get emailChangeLinkInvalidText =>
      'Poți cere un link nou din profil. Dacă ai confirmat deja schimbarea, autentifică-te cu adresa nouă.';
}
