import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:ana_fit_lab/features/client_profile/profile_form_dialog.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import 'client_test_support.dart';

Finder _field(String label) => find.widgetWithText(TextFormField, label);

Future<void> _pick(WidgetTester t, String label, String option) async {
  await t.tap(find.text(label).last);
  await t.pumpAndSettle();
  await t.tap(find.text(option).last);
  await t.pumpAndSettle();
}

Future<void> _fillForm(WidgetTester t, {String height = '172,5'}) async {
  await t.tap(_field('Date of birth'));
  await t.pumpAndSettle();
  await t.tap(find.text('OK'));
  await t.pumpAndSettle();
  await _pick(t, 'Sex', 'Male');
  await t.enterText(_field('Height (cm)'), height);
  await _pick(t, 'Activity level', 'Moderately active');
}

Future<void> _save(WidgetTester t) async {
  await t.tap(find.widgetWithText(FilledButton, 'Save'));
  await t.pumpAndSettle();
}

void main() {
  group('page', () {
    testWidgets(
      'header shows the client name and a read-only badge when paused',
      (t) async {
        await openClient(
          t,
          summary: clientSummaryJson(
            firstName: 'Radu',
            lastName: 'Georgescu',
            relationshipStatus: 'PAUSED',
            canWrite: false,
          ),
        );
        expect(find.text('Radu Georgescu'), findsOneWidget);
        expect(find.text('Read-only'), findsOneWidget);
      },
    );

    testWidgets('sections start loading together with the summary', (t) async {
      var summaryDone = false;
      final early = <String>[];
      FakeHandler section(String name, Object body) => (_) {
        if (!summaryDone) early.add(name);
        return FakeResponse.json(200, body);
      };
      await openClient(
        t,
        summaryHandler: (_) async {
          await Future<void>.delayed(const Duration(milliseconds: 200));
          summaryDone = true;
          return FakeResponse.json(200, clientSummaryJson());
        },
        profileHandler: section('profile', clientProfileJson()),
        healthNotes: section('health-notes', <Object>[]),
        goals: section('goals', <Object>[]),
      );
      expect(find.text('Andrei Popescu'), findsOneWidget);
      expect(early, unorderedEquals(['profile', 'health-notes', 'goals']));
    });

    testWidgets('an active client has no read-only badge', (t) async {
      await openClient(t);
      expect(find.text('Andrei Popescu'), findsOneWidget);
      expect(find.text('Read-only'), findsNothing);
    });

    testWidgets('a client that is not found shows the message', (t) async {
      await openClient(
        t,
        summaryHandler: (_) => FakeResponse.problem(404, 'CLIENT_NOT_FOUND'),
        profileHandler: (_) => FakeResponse.problem(404, 'CLIENT_NOT_FOUND'),
        healthNotes: (_) => FakeResponse.problem(404, 'CLIENT_NOT_FOUND'),
        goals: (_) => FakeResponse.problem(404, 'CLIENT_NOT_FOUND'),
      );
      expect(
        find.text('This client is no longer linked to you.'),
        findsOneWidget,
      );
      expect(find.text('Profile'), findsNothing);
    });

    testWidgets('one failing section does not hide the others', (t) async {
      await openClient(
        t,
        profile: clientProfileJson(),
        goals: (_) => FakeResponse.problem(500, 'INTERNAL_ERROR'),
      );
      expect(find.text('Moderately active'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('No health notes yet.'), findsOneWidget);
    });

    testWidgets('works at phone width', (t) async {
      await openClient(
        t,
        profile: clientProfileJson(),
        size: const Size(390, 844),
      );
      await t.scrollUntilVisible(find.text('Moderately active'), 300);
      expect(find.text('Moderately active'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });

  group('profile section', () {
    testWidgets(
      'profile not completed shows Complete profile for an active coach',
      (t) async {
        await openClient(t);
        expect(
          find.text("This client hasn't completed their profile yet."),
          findsOneWidget,
        );
        expect(find.text('Complete profile'), findsOneWidget);
      },
    );

    testWidgets('profile not completed shows no button when paused', (t) async {
      await openClient(
        t,
        summary: clientSummaryJson(
          relationshipStatus: 'PAUSED',
          canWrite: false,
        ),
      );
      expect(
        find.text("This client hasn't completed their profile yet."),
        findsOneWidget,
      );
      expect(find.text('Complete profile'), findsNothing);
    });

    testWidgets('completed profile shows values and Edit', (t) async {
      await openClient(t, profile: clientProfileJson());
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('May 10, 1990'), findsOneWidget);
      expect(find.text('Male'), findsOneWidget);
      expect(find.text('172.5 cm'), findsOneWidget);
      expect(find.text('Moderately active'), findsOneWidget);
      expect(find.text('Mifflin-St Jeor'), findsOneWidget);
      expect(find.text('Complete profile'), findsNothing);
    });

    testWidgets('a paused client shows values without Edit', (t) async {
      await openClient(
        t,
        summary: clientSummaryJson(
          relationshipStatus: 'PAUSED',
          canWrite: false,
        ),
        profile: clientProfileJson(),
      );
      expect(find.text('Moderately active'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
    });
  });

  group('profile form', () {
    testWidgets('coach form shows the BMR formula field', (t) async {
      await openClient(t, profile: clientProfileJson());
      await t.tap(find.text('Edit'));
      await t.pumpAndSettle();
      final dialog = find.byType(Dialog);
      expect(
        find.descendant(of: dialog, matching: find.text('BMR formula')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('Dietary preference')),
        findsOneWidget,
      );
    });

    testWidgets('saving sends PUT and reloads the section', (t) async {
      Map<String, dynamic>? profile;
      Map<String, dynamic>? sent;
      await openClient(
        t,
        profileHandler: (_) => profile == null
            ? FakeResponse.problem(404, 'CLIENT_PROFILE_NOT_FOUND')
            : FakeResponse.json(200, profile!),
        more: (api) => api.on('PUT', '/clients/c1/profile', (r) {
          sent = r.data as Map<String, dynamic>;
          profile = clientProfileJson();
          return FakeResponse.json(200, profile);
        }),
      );
      await t.tap(find.text('Complete profile'));
      await t.pumpAndSettle();
      await _fillForm(t);
      await _save(t);

      expect(sent, isNotNull);
      expect(sent!['sex'], 'MALE');
      expect(sent!['activityLevel'], 'MODERATE');
      expect(sent!['bmrFormula'], 'MIFFLIN_ST_JEOR');
      expect(find.text('Save'), findsNothing);
      expect(find.text('172.5 cm'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
    });

    testWidgets('comma decimal is accepted', (t) async {
      Map<String, dynamic>? sent;
      await openClient(
        t,
        more: (api) => api.on('PUT', '/clients/c1/profile', (r) {
          sent = jsonDecode(jsonEncode(r.data)) as Map<String, dynamic>;
          return FakeResponse.json(200, clientProfileJson());
        }),
      );
      await t.tap(find.text('Complete profile'));
      await t.pumpAndSettle();
      await _fillForm(t, height: '172,5');
      await _save(t);
      expect(sent!['heightCm'], 172.5);
    });

    testWidgets('height outside 100-250 is rejected before sending', (t) async {
      await openClient(
        t,
        more: (api) => api.on(
          'PUT',
          '/clients/c1/profile',
          (_) => throw TestFailure('must not be sent'),
        ),
      );
      await t.tap(find.text('Complete profile'));
      await t.pumpAndSettle();
      await _fillForm(t, height: '90');
      await _save(t);
      expect(
        find.text('This value is out of the allowed range.'),
        findsOneWidget,
      );
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('missing fields are marked Required', (t) async {
      await openClient(t);
      await t.tap(find.text('Complete profile'));
      await t.pumpAndSettle();
      await _save(t);
      expect(find.text('Required'), findsWidgets);
    });

    testWidgets('server field error is shown under the field', (t) async {
      await openClient(
        t,
        more: (api) => api.on(
          'PUT',
          '/clients/c1/profile',
          (_) => FakeResponse.problem(
            400,
            'VALIDATION_FAILED',
            errors: [
              {'field': 'heightCm', 'code': 'OUT_OF_RANGE'},
            ],
          ),
        ),
      );
      await t.tap(find.text('Complete profile'));
      await t.pumpAndSettle();
      await _fillForm(t);
      await _save(t);
      expect(
        find.text('This value is out of the allowed range.'),
        findsOneWidget,
      );
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('a server field error clears when the field is edited', (
      t,
    ) async {
      await openClient(
        t,
        more: (api) => api.on(
          'PUT',
          '/clients/c1/profile',
          (_) => FakeResponse.problem(
            400,
            'VALIDATION_FAILED',
            errors: [
              {'field': 'heightCm', 'code': 'OUT_OF_RANGE'},
            ],
          ),
        ),
      );
      await t.tap(find.text('Complete profile'));
      await t.pumpAndSettle();
      await _fillForm(t);
      await _save(t);
      expect(
        find.text('This value is out of the allowed range.'),
        findsOneWidget,
      );
      await t.enterText(_field('Height (cm)'), '173');
      await t.pump();
      expect(
        find.text('This value is out of the allowed range.'),
        findsNothing,
      );
    });

    testWidgets('height is shown and prefilled in the user locale', (t) async {
      await openClient(t, locale: 'ro', profile: clientProfileJson());
      expect(find.text('172,5 cm'), findsOneWidget);
      await t.tap(find.text('Editează'));
      await t.pumpAndSettle();
      expect(
        t.widget<TextFormField>(_field('Înălțime (cm)')).controller!.text,
        '172,5',
      );
    });

    testWidgets('date picker offers exactly the accepted birth dates', (
      t,
    ) async {
      await openClient(t);
      await t.tap(find.text('Complete profile'));
      await t.pumpAndSettle();
      await t.tap(_field('Date of birth'));
      await t.pumpAndSettle();
      final picker = t.widget<DatePickerDialog>(find.byType(DatePickerDialog));
      // testNow is 2026-10-11.
      expect(picker.firstDate, DateTime(1926, 10, 11));
      expect(picker.lastDate, DateTime(2012, 10, 11));
    });

    testWidgets('write after access lost shows client not found', (t) async {
      await openClient(
        t,
        more: (api) => api.on(
          'PUT',
          '/clients/c1/profile',
          (_) => FakeResponse.problem(404, 'CLIENT_NOT_FOUND'),
        ),
      );
      await t.tap(find.text('Complete profile'));
      await t.pumpAndSettle();
      await _fillForm(t);
      await _save(t);
      expect(
        find.text('This client is no longer linked to you.'),
        findsOneWidget,
      );
    });

    testWidgets('form fits a phone', (t) async {
      await openClient(t, size: const Size(390, 844));
      await t.scrollUntilVisible(find.text('Complete profile'), 300);
      await t.tap(find.text('Complete profile'));
      await t.pumpAndSettle();
      expect(find.text('BMR formula'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });

  group('birth date bounds', () {
    final now = DateTime(2026, 10, 11, 15);

    test('accepted from today - 100 years to today - 14 years', () {
      expect(birthDateAccepted(DateTime(1926, 10, 11), now), isTrue);
      expect(birthDateAccepted(DateTime(1926, 10, 10), now), isFalse);
      expect(birthDateAccepted(DateTime(2012, 10, 11), now), isTrue);
      expect(birthDateAccepted(DateTime(2012, 10, 12), now), isFalse);
    });

    test('29 February counts back to 28 February, as on the server', () {
      final leap = DateTime(2028, 2, 29);
      expect(birthDateBounds(leap).latest, DateTime(2014, 2, 28));
      expect(birthDateBounds(leap).earliest, DateTime(1928, 2, 29));
    });
  });
}
