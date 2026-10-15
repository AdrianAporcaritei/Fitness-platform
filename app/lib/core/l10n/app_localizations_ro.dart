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
  String homeGreeting(String firstName) {
    return 'Salut, $firstName';
  }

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
  String get navMealPlans => 'Planuri alimentare';

  @override
  String get navChat => 'Chat';

  @override
  String get navComingSoon => 'În curând';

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
}
