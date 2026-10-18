import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../coach/coach_test_support.dart';

/// Registers the four read endpoints of client `c1`. [profile] null = not
/// completed (404 CLIENT_PROFILE_NOT_FOUND); [profileHandler] overrides it.
void clientRoutes(
  FakeApi api, {
  Map<String, dynamic>? summary,
  Map<String, dynamic>? profile,
  FakeHandler? profileHandler,
  FakeHandler? goals,
}) {
  api.on(
    'GET',
    '/clients/c1',
    (_) => FakeResponse.json(200, summary ?? clientSummaryJson()),
  );
  api.on(
    'GET',
    '/clients/c1/profile',
    profileHandler ??
        (_) => profile == null
            ? FakeResponse.problem(404, 'CLIENT_PROFILE_NOT_FOUND')
            : FakeResponse.json(200, profile),
  );
  api.on(
    'GET',
    '/clients/c1/health-notes',
    (_) => FakeResponse.json(200, <Object>[]),
  );
  api.on(
    'GET',
    '/clients/c1/goals',
    goals ?? (_) => FakeResponse.json(200, <Object>[]),
  );
}

Future<FakeApi> openClient(
  WidgetTester t, {
  Map<String, dynamic>? summary,
  Map<String, dynamic>? profile,
  FakeHandler? profileHandler,
  FakeHandler? goals,
  void Function(FakeApi api)? more,
  Size? size,
}) => pumpCoach(
  t,
  location: '/coach/clients/c1',
  size: size,
  setup: (api) {
    clientRoutes(
      api,
      summary: summary,
      profile: profile,
      profileHandler: profileHandler,
      goals: goals,
    );
    more?.call(api);
  },
);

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

    testWidgets('an active client has no read-only badge', (t) async {
      await openClient(t);
      expect(find.text('Andrei Popescu'), findsOneWidget);
      expect(find.text('Read-only'), findsNothing);
    });

    testWidgets('a client that is not found shows the message', (t) async {
      await pumpCoach(
        t,
        location: '/coach/clients/c1',
        setup: (api) => api.on(
          'GET',
          '/clients/c1',
          (_) => FakeResponse.problem(404, 'CLIENT_NOT_FOUND'),
        ),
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
      await t.tap(find.text('Complete profile'));
      await t.pumpAndSettle();
      expect(find.text('BMR formula'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });
}
