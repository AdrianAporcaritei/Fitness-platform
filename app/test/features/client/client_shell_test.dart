import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:ana_fit_lab/features/client/client_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/avatar_finders.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../nutrition/client_meal_day_support.dart';

/// What the profile page loads for the fixture client.
void _profileRoutes(FakeApi api) {
  const own = '/clients/11111111-1111-1111-1111-111111111111';
  api.on('GET', own, (_) => FakeResponse.json(200, clientSummaryJson()));
  api.on('GET', '$own/health-notes', (_) => FakeResponse.json(200, <Object>[]));
  api.on('GET', '$own/goals', (_) => FakeResponse.json(200, <Object>[]));
  // ... and the progress page its measurements.
  api.on(
    'GET',
    '$own/measurements',
    (_) => FakeResponse.json(200, measurementListJson([])),
  );
  // The meals page loads the week and today's diary (no plan).
  api.on(
    'GET',
    '$own/meal-days',
    (_) => FakeResponse.json(200, mealDayRangeJson(dates: [])),
  );
  api.on(
    'GET',
    '$own/diary/2026-11-18',
    (_) => FakeResponse.json(
      200,
      diaryDayJson(date: '2026-11-18', today: '2026-11-18'),
    ),
  );
  // Home loads today's workouts.
  api.on(
    'GET',
    '/me/workouts/today',
    (_) => FakeResponse.json(200, clientTodayJson(today: [])),
  );
  // ... and the workout page its workout.
  api.on(
    'GET',
    '/me/workouts/w1',
    (_) => FakeResponse.json(200, clientWorkoutJson()),
  );
}

Future<FakeApi> _pumpClient(
  WidgetTester t, {
  String location = '/home',
  Size size = const Size(1280, 900),
  String status = 'ACTIVE',
  String locale = 'en',
  String? avatar,
}) async {
  final api = FakeApi();
  _profileRoutes(api);
  final store = MemoryTokenStore();
  await store.write('r1', testNow.add(const Duration(days: 10)));
  api.on(
    'POST',
    '/auth/refresh',
    (_) => FakeResponse.json(
      200,
      tokenJson(
        now: testNow,
        user: userJson(
          role: 'CLIENT',
          status: status,
          locale: locale,
          avatar: avatar,
        ),
      ),
    ),
  );
  await pumpApp(t, api: api, store: store, initialLocation: location);
  t.view.physicalSize = size;
  await t.pumpAndSettle();
  return api;
}

void main() {
  testWidgets('bottomBarOnNarrow', (t) async {
    await _pumpClient(t, size: const Size(600, 900));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    for (final l in [
      'Home',
      'Workouts',
      'Meals',
      'Progress',
      'Messages',
      'Profile',
    ]) {
      expect(
        find.descendant(of: find.byType(NavigationBar), matching: find.text(l)),
        findsOneWidget,
        reason: l,
      );
    }
  });

  testWidgets('railOnWide', (t) async {
    await _pumpClient(t);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('breakpoint is the coach one', (t) async {
    expect(clientShellBreakpoint, 840.0);
  });

  testWidgets('tapsNavigate', (t) async {
    await _pumpClient(t, size: const Size(600, 900));
    Future<void> tapNav(String label) async {
      await t.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
      );
      await t.pumpAndSettle();
    }

    await tapNav('Workouts');
    expect(currentLocation(t), '/workouts');
    await tapNav('Meals');
    expect(currentLocation(t), '/meals');
    await tapNav('Progress');
    expect(currentLocation(t), '/progress');
    await tapNav('Messages');
    expect(currentLocation(t), '/messages');
    await tapNav('Profile');
    expect(currentLocation(t), '/profile');
    await tapNav('Home');
    expect(currentLocation(t), '/home');
  });

  testWidgets('progressDestination', (t) async {
    await _pumpClient(t, size: const Size(600, 900));
    final labels = t
        .widgetList<NavigationDestination>(find.byType(NavigationDestination))
        .map((d) => d.label)
        .toList();
    expect(labels, [
      'Home',
      'Workouts',
      'Meals',
      'Progress',
      'Messages',
      'Profile',
    ]);
    await t.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Progress'),
      ),
    );
    await t.pumpAndSettle();
    expect(currentLocation(t), '/progress');
    expect(
      t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      3,
    );
  });

  testWidgets('mealsDestinationBetweenWorkoutsAndProgress', (t) async {
    await _pumpClient(t, size: const Size(600, 900));
    final labels = t
        .widgetList<NavigationDestination>(find.byType(NavigationDestination))
        .map((d) => d.label)
        .toList();
    expect(labels.indexOf('Meals'), 2);
    await t.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Meals'),
      ),
    );
    await t.pumpAndSettle();
    expect(currentLocation(t), '/meals');
    expect(
      t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );
    // Today's diary, open for logging.
    expect(find.byKey(const Key('diary-add-BREAKFAST')), findsOneWidget);
  });

  testWidgets('mealsPageLinksToMyFoods', (t) async {
    final api = await _pumpClient(t, location: '/meals');
    api.on(
      'GET',
      '/foods',
      (_) => FakeResponse.json(200, foodPageJson([foodJson(name: 'Oats')])),
    );
    await t.tap(find.text('My foods'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/meals/foods');
    expect(find.text('Oats'), findsOneWidget);
    // Still under the Meals destination.
    expect(
      t.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex,
      2,
    );
  });

  testWidgets('workout detail highlights Workouts', (t) async {
    await _pumpClient(t, location: '/workouts/w1', size: const Size(600, 900));
    expect(
      t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
  });

  testWidgets('Romanian labels', (t) async {
    await _pumpClient(t, locale: 'ro');
    for (final l in [
      'Acasă',
      'Antrenamente',
      'Mese',
      'Progres',
      'Mesaje',
      'Profil',
    ]) {
      expect(find.text(l), findsWidgets, reason: l);
    }
  });

  testWidgets('pending client sees the email banner', (t) async {
    await _pumpClient(t, status: 'PENDING');
    expect(find.text('Resend'), findsOneWidget);
  });

  for (final wide in [false, true]) {
    final size = wide ? const Size(1280, 900) : const Size(390, 844);
    final bar = wide ? NavigationRail : NavigationBar;
    final where = wide ? 'rail' : 'bottom bar';

    testWidgets('the Profile tab shows the avatar ($where)', (t) async {
      await _pumpClient(t, size: size, avatar: 'coach-bear');
      Finder inNav(Finder f) =>
          find.descendant(of: find.byType(bar), matching: f);
      expect(inNav(avatarImage('coach-bear')), findsOneWidget);
      expect(inNav(find.byIcon(Icons.person_outline)), findsNothing);
      // As big as the other icons, so the labels stay in line.
      final tab = inNav(find.byKey(const ValueKey('nav-avatar')));
      expect(t.getSize(tab), const Size(24, 24));

      await t.tap(inNav(find.text('Profile')));
      await t.pumpAndSettle();
      final selected = inNav(find.byKey(const ValueKey('nav-avatar-selected')));
      expect(t.getSize(selected), const Size(24, 24));
      expect(inNav(avatarImage('coach-bear')), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('the Profile tab keeps the person without one ($where)', (
      t,
    ) async {
      await _pumpClient(t, size: size);
      expect(
        find.descendant(
          of: find.byType(bar),
          matching: find.byIcon(Icons.person_outline),
        ),
        findsOneWidget,
      );
    });
  }

  for (final wide in [false, true]) {
    testWidgets(wide ? 'signOutOnWide' : 'signOutOnNarrow', (t) async {
      final api = await _pumpClient(
        t,
        size: wide ? const Size(1280, 900) : const Size(600, 900),
      );
      api.on('POST', '/auth/logout', (_) => FakeResponse.empty(204));
      await t.tap(find.byTooltip('Sign out'));
      await t.pumpAndSettle();
      expect(api.count('POST', '/auth/logout'), 1);
      expect(currentLocation(t), startsWith('/login'));
    });
  }
}
