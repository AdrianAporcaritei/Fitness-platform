/// The terms and the privacy policy. Kept here rather than in the ARB files:
/// they are whole documents, versioned together.
library;

/// Sent with every acceptance. When a change needs a new acceptance, change it
/// together with `ConsentService.CURRENT_VERSION` in the backend: every user
/// is asked again.
const legalVersion = '2026-12-23';

// deploy/release.sh refuses to publish while this file contains a TODO marker.
const _operator = 'Adrian Aporcaritei';
const _contact = 'privacy@fitlabprogress.com';

enum LegalDocument { terms, privacy }

/// A titled block; a line starting with `- ` is a list item.
class LegalSection {
  const LegalSection(this.title, this.lines);

  final String title;
  final List<String> lines;
}

List<LegalSection> legalSections(LegalDocument document, String language) =>
    switch ((document, language)) {
      (LegalDocument.terms, 'ro') => _termsRo,
      (LegalDocument.terms, _) => _termsEn,
      (LegalDocument.privacy, 'ro') => _privacyRo,
      (LegalDocument.privacy, _) => _privacyEn,
    };

const _privacyEn = [
  LegalSection('Who is responsible for your data', [
    'Ana Fit Lab is operated by $_operator. For anything about your data, write to $_contact.',
    'Your coach also decides how to use the data you share with them for your coaching.',
  ]),
  LegalSection('What we store', [
    '- Account: name, email, password (only in a protected form we cannot read), language, time zone and sign-in times.',
    '- For clients, profile and health data: birth date, sex, height, weight, body measurements, body composition, activity level, dietary preference, goals, and notes about injuries or limitations.',
    '- For clients, activity: workouts and results, meal plans, food diary, targets, tasks and reviews.',
    '- Messages between coach and client, and notifications.',
    '- Security records: important actions on the account and data, with time and IP address.',
    'We do not use advertising, analytics or tracking cookies. Your browser stores only what keeps you signed in and your language choice.',
  ]),
  LegalSection('Why we use it', [
    '- To provide the service you signed up for: your account and the coaching between coach and client.',
    '- Health data: only with your explicit consent, given when you sign up.',
    '- To keep the service secure and prevent abuse, which is our legitimate interest.',
  ]),
  LegalSection('Who can see it', [
    '- Your current coach sees your profile, health data, plans, results and diary. If you change coach, the new coach sees this history too, but not your messages with the former coach. A former coach keeps access only to your conversation.',
    '- The people who run the platform can reach the data only as far as needed to operate and repair it.',
    '- Companies that work for us: Contabo, Germany (server in the European Union), Cloudflare, USA (encrypted backups stored in the European Union; it cannot read them) and Brevo, France (account emails such as confirmation and password reset; it receives your email address and name).',
    'We do not sell your data.',
  ]),
  LegalSection('How long we keep it', [
    '- Your data stays while you have an account. When a client deletes their account, all of it is permanently deleted at once.',
    '- Encrypted backups are deleted after about 14 days, so deleted data can remain in them until then.',
    '- Notifications are deleted after 90 days. Security records stay, but without your identity once the account is deleted.',
  ]),
  LegalSection('Your rights', [
    'You can ask for access to your data, a copy of it, correction, deletion, restriction or transfer, and you can object to its use. Write to $_contact; we answer within one month.',
    'Clients can delete their account on the profile page. Coaches can ask for it by email.',
    'You can withdraw your consent for health data at any time. The app cannot work for a client without this data, so withdrawing means deleting the account. It does not affect what was done before.',
    'You can also complain to the Romanian data protection authority, ANSPDCP (www.dataprotection.ro), or to the authority where you live.',
  ]),
  LegalSection('Age and changes', [
    'The app is only for people aged 18 or over.',
    'If we change this policy in an important way, we ask you to read and accept the new version.',
  ]),
];

const _privacyRo = [
  LegalSection('Cine răspunde de datele tale', [
    'Ana Fit Lab este operat de $_operator. Pentru orice întrebare despre datele tale, scrie la $_contact.',
    'Și coach-ul tău decide cum folosește, pentru antrenarea ta, datele pe care i le oferi.',
  ]),
  LegalSection('Ce date păstrăm', [
    '- Cont: nume, email, parolă (doar într-o formă protejată, pe care nu o putem citi), limbă, fus orar și momentele autentificării.',
    '- Pentru clienți, date de profil și de sănătate: data nașterii, sex, înălțime, greutate, măsurători corporale, compoziție corporală, nivel de activitate, preferință alimentară, obiective și note despre accidentări sau limitări.',
    '- Pentru clienți, activitate: antrenamente și rezultate, planuri alimentare, jurnal alimentar, ținte, sarcini și evaluări.',
    '- Mesajele dintre coach și client și notificările.',
    '- Înregistrări de securitate: acțiunile importante asupra contului și datelor, cu momentul și adresa IP.',
    'Nu folosim publicitate, statistici sau cookie-uri de urmărire. Browserul tău păstrează doar ce te ține autentificat și limba aleasă.',
  ]),
  LegalSection('De ce le folosim', [
    '- Ca să îți oferim serviciul pentru care te-ai înscris: contul și colaborarea dintre coach și client.',
    '- Datele de sănătate: doar cu acordul tău explicit, dat la înregistrare.',
    '- Ca să menținem serviciul sigur și să prevenim abuzurile, ceea ce reprezintă interesul nostru legitim.',
  ]),
  LegalSection('Cine le poate vedea', [
    '- Coach-ul tău actual vede profilul, datele de sănătate, planurile, rezultatele și jurnalul. Dacă schimbi coach-ul, cel nou vede și acest istoric, dar nu și mesajele cu fostul coach. Fostul coach păstrează acces doar la conversația voastră.',
    '- Persoanele care administrează platforma pot ajunge la date doar cât e necesar ca să o întrețină și să o repare.',
    '- Companii care lucrează pentru noi: Contabo, Germania (server în Uniunea Europeană), Cloudflare, SUA (copii de siguranță criptate, păstrate în Uniunea Europeană; nu le poate citi) și Brevo, Franța (emailuri de cont, cum ar fi confirmarea și resetarea parolei; primește adresa ta de email și numele).',
    'Nu îți vindem datele.',
  ]),
  LegalSection('Cât timp le păstrăm', [
    '- Datele rămân cât timp ai cont. Când un client își șterge contul, toate se șterg definitiv, imediat.',
    '- Copiile de siguranță criptate se șterg după aproximativ 14 zile, deci datele șterse pot rămâne în ele până atunci.',
    '- Notificările se șterg după 90 de zile. Înregistrările de securitate rămân, dar fără identitatea ta după ștergerea contului.',
  ]),
  LegalSection('Drepturile tale', [
    'Poți cere acces la datele tale, o copie a lor, corectarea, ștergerea, restricționarea sau transferul lor și te poți opune folosirii lor. Scrie la $_contact; răspundem în cel mult o lună.',
    'Clienții își pot șterge contul din pagina de profil. Coach-ii pot cere ștergerea prin email.',
    'Îți poți retrage oricând acordul pentru datele de sănătate. Aplicația nu poate funcționa pentru un client fără aceste date, deci retragerea înseamnă ștergerea contului. Ea nu afectează ce s-a făcut înainte.',
    'Poți depune și o plângere la ANSPDCP (www.dataprotection.ro) sau la autoritatea din țara în care locuiești.',
  ]),
  LegalSection('Vârstă și modificări', [
    'Aplicația este doar pentru persoane de cel puțin 18 ani.',
    'Dacă schimbăm această politică în mod important, îți cerem să citești și să accepți noua versiune.',
  ]),
];

const _termsEn = [
  LegalSection('The service', [
    'Ana Fit Lab, operated by $_operator, lets coaches manage clients: workout and meal plans, food diary, progress and messages. By creating an account you accept these terms.',
  ]),
  LegalSection('Your account', [
    '- You must be at least 18.',
    '- Give correct information and keep your password to yourself.',
    '- A client account is created with an invitation from a coach.',
  ]),
  LegalSection('Not medical advice', [
    'The app and its calculations are for general fitness and nutrition. They do not replace a doctor or dietitian. Talk to a doctor before starting a programme, especially if you have a condition, are injured or pregnant. Stop and get help if you feel unwell.',
  ]),
  LegalSection('Coaches and clients', [
    '- The coach is responsible for the plans and advice they give and for having the qualifications the law requires.',
    '- Any payment or agreement between coach and client is between them; the platform is not part of it.',
    '- A coach may use client data only for coaching that client and must keep it confidential.',
  ]),
  LegalSection('Fair use', [
    'Do not use the app for anything illegal, to harass others, to reach data that is not yours or to disrupt the service. We can suspend accounts that do.',
  ]),
  LegalSection('Availability and responsibility', [
    'We work to keep the service available and correct, but interruptions and errors can happen. We are responsible as the law provides; nothing here limits rights that the law does not allow to be limited, including your rights as a consumer.',
  ]),
  LegalSection('Ending', [
    'You can stop using the app at any time. Clients can delete their account on the profile page; coaches can ask for it at $_contact.',
  ]),
  LegalSection('Law, changes and contact', [
    'Romanian law applies, together with the consumer protection of the country where you live.',
    'If we change these terms in an important way, we ask you to accept the new version.',
    'Contact: $_contact.',
  ]),
];

const _termsRo = [
  LegalSection('Serviciul', [
    'Ana Fit Lab, operat de $_operator, îi ajută pe coachi să lucreze cu clienții: planuri de antrenament și alimentare, jurnal alimentar, progres și mesaje. Prin crearea unui cont accepți acești termeni.',
  ]),
  LegalSection('Contul tău', [
    '- Trebuie să ai cel puțin 18 ani.',
    '- Oferă informații corecte și nu da nimănui parola.',
    '- Contul de client se creează cu o invitație de la un coach.',
  ]),
  LegalSection('Nu este sfat medical', [
    'Aplicația și calculele ei sunt pentru fitness și nutriție în general. Nu înlocuiesc un medic sau un dietetician. Vorbește cu un medic înainte de a începe un program, mai ales dacă ai o afecțiune, ești accidentat(ă) sau însărcinată. Oprește-te și cere ajutor dacă te simți rău.',
  ]),
  LegalSection('Coachi și clienți', [
    '- Coach-ul răspunde de planurile și sfaturile pe care le dă și de calificările cerute de lege.',
    '- Orice plată sau înțelegere dintre coach și client îi privește doar pe ei; platforma nu este parte.',
    '- Coach-ul poate folosi datele clientului doar pentru antrenarea lui și trebuie să le păstreze confidențiale.',
  ]),
  LegalSection('Folosire corectă', [
    'Nu folosi aplicația pentru ceva ilegal, pentru a hărțui, pentru a ajunge la date care nu sunt ale tale sau pentru a perturba serviciul. Putem suspenda conturile care fac asta.',
  ]),
  LegalSection('Disponibilitate și răspundere', [
    'Ne străduim ca serviciul să fie disponibil și corect, dar pot apărea întreruperi și erori. Răspundem așa cum prevede legea; nimic de aici nu limitează drepturi pe care legea nu permite să fie limitate, inclusiv drepturile tale de consumator.',
  ]),
  LegalSection('Încetare', [
    'Poți renunța oricând la aplicație. Clienții își pot șterge contul din pagina de profil; coachii pot cere ștergerea la $_contact.',
  ]),
  LegalSection('Lege, modificări și contact', [
    'Se aplică legea română, împreună cu protecția consumatorului din țara în care locuiești.',
    'Dacă schimbăm acești termeni în mod important, îți cerem să accepți noua versiune.',
    'Contact: $_contact.',
  ]),
];
