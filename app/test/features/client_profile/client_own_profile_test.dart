import 'dart:convert';

import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:ana_fit_lab/core/widgets/form_error_banner.dart';
import 'package:ana_fit_lab/features/account/account_card.dart';
import 'package:ana_fit_lab/features/client_profile/delete_account_dialog.dart';
import 'package:ana_fit_lab/features/client_profile/profile_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

const _id = '11111111-1111-1111-1111-111111111111';

/// [profile] null = not completed yet.
Future<FakeApi> _openOwn(
  WidgetTester t, {
  required List<Map<String, dynamic>> goals,
  Map<String, dynamic>? profile = const {},
  String locale = 'en',
  void Function(FakeApi api)? more,
}) async {
  final api = FakeApi();
  final store = MemoryTokenStore();
  await store.write('r1', testNow.add(const Duration(days: 10)));
  api.on(
    'POST',
    '/auth/refresh',
    (_) => FakeResponse.json(
      200,
      tokenJson(
        now: testNow,
        user: userJson(role: 'CLIENT', status: 'ACTIVE', locale: locale),
      ),
    ),
  );
  api.on(
    'GET',
    '/clients/$_id',
    (_) => FakeResponse.json(200, clientSummaryJson(id: _id)),
  );
  api.on(
    'GET',
    '/clients/$_id/profile',
    (_) => profile == null
        ? FakeResponse.problem(404, 'CLIENT_PROFILE_NOT_FOUND')
        : FakeResponse.json(200, clientProfileJson()),
  );
  api.on(
    'GET',
    '/clients/$_id/health-notes',
    (_) => FakeResponse.json(200, <Object>[]),
  );
  api.on('GET', '/clients/$_id/goals', (_) => FakeResponse.json(200, goals));
  api.on(
    'GET',
    '/clients/$_id/measurements',
    (_) => FakeResponse.json(200, measurementListJson([])),
  );
  api.on(
    'GET',
    '/clients/$_id/nutrition-targets',
    (_) => FakeResponse.json(200, <Object>[]),
  );
  more?.call(api);
  await pumpApp(t, api: api, store: store, initialLocation: '/profile');
  // Tall enough to build the sections below the account card.
  t.view.physicalSize = const Size(1280, 1800);
  await t.pumpAndSettle();
  return api;
}

void main() {
  testWidgets('ownProfileShowsProgressCard', (t) async {
    await _openOwn(t, goals: []);
    expect(find.text('No measurements yet'), findsOneWidget);
    await t.ensureVisible(find.text('View progress'));
    await t.tap(find.text('View progress'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/progress');
  });

  testWidgets('clientOwnProfileHasNoOverviewCard', (t) async {
    final api = await _openOwn(t, goals: []);
    expect(find.text('Overview'), findsNothing);
    expect(api.count('GET', '/clients/$_id/overview'), 0);
  });

  testWidgets('client form hides the BMR formula field', (t) async {
    await _openOwn(t, goals: []);
    expect(currentLocation(t), '/profile');
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    final dialog = find.byType(Dialog);
    expect(
      find.descendant(of: dialog, matching: find.text('Dietary preference')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('BMR formula')),
      findsNothing,
    );
  });

  testWidgets('the profile offers to delete the account', (t) async {
    await _openOwn(t, goals: []);
    t.view.physicalSize = const Size(1280, 3000);
    await t.pumpAndSettle();

    await t.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
    await t.pumpAndSettle();

    expect(find.byType(DeleteAccountDialog), findsOneWidget);
    expect(find.text("This can't be undone."), findsOneWidget);
  });

  testWidgets('the account card is above the profile sections', (t) async {
    await _openOwn(t, goals: []);
    final card = find.byType(AccountCard);
    expect(card, findsOneWidget);
    expect(
      t.getBottomLeft(card).dy,
      lessThan(t.getTopLeft(find.byType(ProfileSection)).dy),
    );
  });

  testWidgets('a new name replaces the old one on the whole page', (t) async {
    var renamed = false;
    await _openOwn(
      t,
      goals: [],
      more: (api) {
        api.on(
          'GET',
          '/clients/$_id',
          (_) => FakeResponse.json(
            200,
            clientSummaryJson(id: _id, firstName: renamed ? 'Maria' : 'Ana'),
          ),
        );
        api.on('PATCH', '/me', (_) {
          renamed = true;
          return FakeResponse.json(
            200,
            userJson(status: 'ACTIVE', firstName: 'Maria'),
          );
        });
      },
    );
    await t.tap(find.text('Change name'));
    await t.pumpAndSettle();
    await t.enterText(
      find.widgetWithText(TextFormField, 'First name'),
      'Maria',
    );
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    expect(find.text('Maria Popescu'), findsNWidgets(2));
    expect(find.text('Ana Popescu'), findsNothing);
  });

  testWidgets('wording speaks to the client', (t) async {
    await _openOwn(t, goals: [], profile: null);
    expect(
      find.text("You haven't completed your profile yet."),
      findsOneWidget,
    );
    await t.tap(find.text('Complete profile'));
    await t.pumpAndSettle();
    expect(find.text('My profile'), findsOneWidget);
  });

  testWidgets('wording speaks to the client in Romanian', (t) async {
    await _openOwn(t, goals: [], profile: null, locale: 'ro');
    expect(find.text('Nu ți-ai completat încă profilul.'), findsOneWidget);
    await t.tap(find.text('Completează profilul'));
    await t.pumpAndSettle();
    expect(find.text('Profilul meu'), findsOneWidget);
  });

  testWidgets('an error for a field the client does not see is a banner', (
    t,
  ) async {
    await _openOwn(
      t,
      goals: [],
      more: (api) => api.on(
        'PUT',
        '/clients/$_id/profile',
        (_) => FakeResponse.problem(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'bmrFormula', 'code': 'OUT_OF_RANGE'},
          ],
        ),
      ),
    );
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(FormErrorBanner),
        matching: find.text('This value is out of the allowed range.'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('client can add a goal and close a goal set by the coach', (
    t,
  ) async {
    final goals = <Map<String, dynamic>>[
      goalJson(
        id: 'g1',
        setBy: authorJson(role: 'COACH'),
        canEdit: false,
        canChangeStatus: true,
      ),
    ];
    Map<String, dynamic>? created;
    Map<String, dynamic>? closed;
    await _openOwn(
      t,
      goals: goals,
      more: (api) {
        api.on(
          'GET',
          '/clients/$_id/goals',
          (_) => FakeResponse.json(200, goals),
        );
        api.on('POST', '/clients/$_id/goals', (r) {
          created = jsonDecode(jsonEncode(r.data)) as Map<String, dynamic>;
          goals.add(goalJson(id: 'g2', type: 'CUSTOM', description: 'Run 5k'));
          return FakeResponse.json(201, goals.last);
        });
        api.on('PATCH', '/clients/$_id/goals/g1', (r) {
          closed = jsonDecode(jsonEncode(r.data)) as Map<String, dynamic>;
          goals[0] = goalJson(
            id: 'g1',
            status: 'ACHIEVED',
            canEdit: false,
            canChangeStatus: false,
          );
          return FakeResponse.json(200, goals[0]);
        });
      },
    );

    await t.tap(find.text('Mark achieved'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Mark achieved'));
    await t.pumpAndSettle();
    expect(closed, {'status': 'ACHIEVED'});

    await t.tap(find.text('Add goal'));
    await t.pumpAndSettle();
    await t.tap(find.text('Type').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Custom').last);
    await t.pumpAndSettle();
    await t.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Run 5k',
    );
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    expect(created!['type'], 'CUSTOM');
    expect(created!['description'], 'Run 5k');
  });
}
