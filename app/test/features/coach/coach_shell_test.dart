import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/auth/auth_controller.dart';
import 'package:ana_fit_lab/features/coach/workouts/workouts_tabs.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../../support/widget_harness.dart';
import 'coach_test_support.dart';
import '../../support/app_container.dart';
import '../../support/avatar_finders.dart';

void main() {
  testWidgets('sidebar: every item is live, Messages included', (t) async {
    await pumpCoach(t);
    for (final label in [
      'Dashboard',
      'Clients',
      'Workouts',
      'Nutrition',
      'Messages',
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(find.text('Coming soon'), findsNothing);

    expect(find.byType(Drawer), findsNothing);
  });

  testWidgets('Workouts opens the workout library', (t) async {
    await pumpCoach(t);
    await t.tap(find.text('Workouts'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/workouts/library');
    expect(find.byType(WorkoutsTabs), findsOneWidget);
    expect(find.text('Exercises'), findsOneWidget);
    // The selected sidebar item is drawn bold.
    final label = t.widget<Text>(find.text('Workouts').first);
    expect(label.style?.fontWeight, FontWeight.w600);
    final clients = t.widget<Text>(find.text('Clients'));
    // Unselected items use the bodyMedium role (no 14 px medium role).
    expect(clients.style?.fontWeight, FontWeight.w400);
  });

  testWidgets('dashboardItemNavigatesAndIsSelected', (t) async {
    await pumpCoach(t);
    expect(
      t.widget<Text>(find.text('Dashboard')).style?.fontWeight,
      FontWeight.w400,
    );
    await t.tap(find.text('Dashboard'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/dashboard');
    // The sidebar item comes first; the page title is the second.
    final label = t.widget<Text>(find.text('Dashboard').first);
    expect(label.style?.fontWeight, FontWeight.w600);
    final clients = t.widget<Text>(find.text('Clients'));
    expect(clients.style?.fontWeight, FontWeight.w400);
  });

  testWidgets('nutritionItemNavigatesToFoods', (t) async {
    await pumpCoach(
      t,
      setup: (api) => api.on(
        'GET',
        '/foods',
        (_) => FakeResponse.json(200, foodPageJson([])),
      ),
    );
    await t.tap(find.text('Nutrition'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/nutrition/foods');
    expect(find.text('Foods'), findsOneWidget);
    final label = t.widget<Text>(find.text('Nutrition'));
    expect(label.style?.fontWeight, FontWeight.w600);
  });

  testWidgets('Workouts stays selected on a new workout', (t) async {
    await pumpCoach(t, location: '/coach/workouts/library/new');
    final label = t.widget<Text>(find.text('Workouts').first);
    expect(label.style?.fontWeight, FontWeight.w600);
  });

  testWidgets('tabs: Workouts is selected, Exercises navigates', (t) async {
    await pumpCoach(t, location: '/coach/workouts/library');
    final bar = t.widget<TabBar>(find.byType(TabBar));
    expect(
      bar.controller ?? DefaultTabController.of(t.element(find.byType(TabBar))),
      isNotNull,
    );
    expect(DefaultTabController.of(t.element(find.byType(TabBar))).index, 0);
    await t.tap(
      find.descendant(
        of: find.byType(TabBar),
        matching: find.text('Exercises'),
      ),
    );
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/workouts/exercises');
    expect(DefaultTabController.of(t.element(find.byType(TabBar))).index, 2);
  });

  testWidgets('tabs: Plans is second and selected on a plan', (t) async {
    await pumpWidgetInApp(
      t,
      const WorkoutsTabs(location: '/coach/workouts/plans/abc'),
    );
    final tabs = t.widgetList<Tab>(find.byType(Tab)).map((x) => x.text);
    expect(tabs, ['Workouts', 'Plans', 'Exercises', 'Calendar']);
    expect(DefaultTabController.of(t.element(find.byType(TabBar))).index, 1);
  });

  testWidgets('shows the coach and signs out', (t) async {
    final api = await pumpCoach(t);
    api.on('POST', '/auth/logout', (_) => FakeResponse.empty(204));
    expect(find.text('Ana Popescu'), findsOneWidget);
    await t.tap(find.byTooltip('Sign out'));
    await t.pumpAndSettle();
    expect(currentLocation(t), startsWith('/login'));
    expect(api.count('POST', '/auth/logout'), 1);
  });

  testWidgets('unverified coach sees the confirm-email banner', (t) async {
    await pumpCoach(t, status: 'PENDING');
    expect(
      find.text('Confirm your email – we sent a link to ana@example.ro'),
      findsOneWidget,
    );
  });

  testWidgets('narrow screen: sidebar moves into a drawer', (t) async {
    await pumpCoach(t, size: const Size(700, 900));
    expect(find.text('Nutrition'), findsNothing);
    await t.tap(find.byTooltip('Open menu'));
    await t.pumpAndSettle();
    expect(find.text('Nutrition'), findsOneWidget);

    await t.tap(find.text('Clients').last);
    await t.pumpAndSettle();
    expect(find.text('Nutrition'), findsNothing);
    expect(currentLocation(t), '/coach/clients');
  });

  testWidgets('sidebar shows the chosen avatar', (t) async {
    await pumpCoach(
      t,
      setup: (api) => api.on(
        'POST',
        '/auth/refresh',
        (_) => FakeResponse.json(
          200,
          tokenJson(
            now: testNow,
            user: userJson(
              role: 'COACH',
              status: 'ACTIVE',
              avatar: 'coach-bear',
            ),
          ),
        ),
      ),
    );
    expect(avatarImage('coach-bear'), findsOneWidget);
    expect(initialsOf('Ana Popescu', 'AP'), findsNothing);
  });

  testWidgets('the user block opens the profile', (t) async {
    await pumpCoach(t);
    await t.tap(find.byTooltip('Your profile'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/profile');
  });

  testWidgets('the user block in the drawer closes it', (t) async {
    await pumpCoach(t, size: const Size(700, 900));
    await t.tap(find.byTooltip('Open menu'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Your profile'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/profile');
    expect(find.byType(Drawer), findsNothing);
  });

  testWidgets('the user block is reachable by keyboard', (t) async {
    await pumpCoach(t);
    final block = find.byKey(const ValueKey('sidebar-profile'));
    final semantics = t.ensureSemantics();
    expect(
      t.getSemantics(block),
      isSemantics(isButton: true, isFocusable: true, hasTapAction: true),
    );
    semantics.dispose();
    Focus.of(t.element(find.text('Ana Popescu'))).requestFocus();
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/profile');
  });

  testWidgets('the user block follows a new avatar', (t) async {
    final api = await pumpCoach(t);
    api.on(
      'PATCH',
      '/me',
      (_) => FakeResponse.json(
        200,
        userJson(role: 'COACH', status: 'ACTIVE', avatar: 'gym-gorilla'),
      ),
    );
    // Not awaited before pumping: the request sits behind the test's clock.
    final update = appContainer(t)
        .read(authControllerProvider.notifier)
        .updateMe(const UpdateMeRequest(avatar: 'gym-gorilla'));
    await t.pumpAndSettle();
    await update;
    expect(avatarImage('gym-gorilla'), findsOneWidget);
  });

  testWidgets('sidebar shows initials without an avatar', (t) async {
    await pumpCoach(t);
    expect(initialsOf('Ana Popescu', 'AP'), findsOneWidget);
  });
}
