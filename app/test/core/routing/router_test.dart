import 'dart:async';

import 'package:ana_fit_lab/core/api/generated/export.dart' show UserResponse;
import 'package:ana_fit_lab/core/auth/auth_controller.dart';
import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:ana_fit_lab/core/routing/router.dart';
import 'package:ana_fit_lab/features/coach/clients/clients_page.dart';
import 'package:ana_fit_lab/features/coach/dashboard/coach_dashboard_page.dart';
import 'package:ana_fit_lab/features/coach/workouts/library/editor_target.dart';
import 'package:ana_fit_lab/features/coach/workouts/library/workout_editor_page.dart';
import 'package:ana_fit_lab/features/auth/login/login_page.dart';
import 'package:ana_fit_lab/features/client/client_shell.dart';
import 'package:ana_fit_lab/features/client/home/client_home_page.dart';
import 'package:ana_fit_lab/features/admin/admin_security_page.dart';
import 'package:ana_fit_lab/features/admin/admin_shell.dart';
import 'package:ana_fit_lab/features/nutrition/coach/coach_client_meals_page.dart';
import 'package:ana_fit_lab/features/tasks/tasks_page.dart';
import 'package:flutter/material.dart';

import '../../features/nutrition/diary_day_support.dart';

import 'package:flutter_test/flutter_test.dart';

import '../../features/client_profile/client_test_support.dart';
import '../../features/nutrition/client_meal_day_support.dart';
import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

/// A stored refresh token plus a `/auth/refresh` handler: start() signs in.
Future<MemoryTokenStore> _signedInStore(
  FakeApi api, {
  String role = 'CLIENT',
}) async {
  final store = MemoryTokenStore();
  await store.write('r1', testNow.add(const Duration(days: 10)));
  api.on(
    'POST',
    '/auth/refresh',
    (_) => FakeResponse.json(
      200,
      tokenJson(
        now: testNow,
        user: userJson(role: role),
      ),
    ),
  );
  return store;
}

Future<FakeApi> _pumpSignedIn(
  WidgetTester t,
  String location, {
  String role = 'CLIENT',
  void Function(FakeApi api)? setup,
}) async {
  final api = FakeApi();
  api.on(
    'GET',
    '/coach/clients',
    (_) => FakeResponse.json(200, clientPageJson()),
  );
  api.on(
    'GET',
    '/coach/exercises',
    (_) => FakeResponse.json(200, exercisePageJson()),
  );
  api.on(
    'GET',
    '/coach/workouts',
    // One row on whatever page is asked for, so a deep link to page 2 stays.
    (r) => FakeResponse.json(
      200,
      workoutPageJson(
        items: [workoutItemJson()],
        page: int.parse('${r.queryParameters['page'] ?? 0}'),
        totalItems: 40,
      ),
    ),
  );
  api.on(
    'GET',
    '/coach/workout-plans',
    (r) => FakeResponse.json(
      200,
      workoutPlanPageJson(
        items: [workoutPlanSummaryJson()],
        page: int.parse('${r.queryParameters['page'] ?? 0}'),
        totalItems: 40,
      ),
    ),
  );
  api.on(
    'GET',
    '/coach/workout-plans/x',
    (_) => FakeResponse.json(200, workoutPlanJson(id: 'x')),
  );
  api.on(
    'GET',
    '/coach/workout-plans/x/workouts/y',
    (_) => FakeResponse.json(200, planWorkoutJson(id: 'y', planId: 'x')),
  );
  api.on(
    'GET',
    '/coach/exercises/abc',
    (_) => FakeResponse.json(200, exerciseJson(id: 'abc')),
  );
  api.on(
    'GET',
    '/coach/workouts/w1',
    (_) => FakeResponse.json(200, workoutJson()),
  );
  api.on(
    'GET',
    '/me/workouts/w1',
    (_) => FakeResponse.json(200, clientWorkoutJson()),
  );
  api.on(
    'GET',
    '/coach/calendar',
    (_) => FakeResponse.json(200, [calendarEntryJson()]),
  );
  api.on('GET', '/recipes', (_) => FakeResponse.json(200, recipePageJson([])));
  api.on('GET', '/recipes/r1', (_) => FakeResponse.json(200, recipeJson()));
  api.on(
    'GET',
    '/admin/overview',
    (_) => FakeResponse.json(200, adminOverviewJson()),
  );
  setup?.call(api);
  await pumpApp(
    t,
    api: api,
    store: await _signedInStore(api, role: role),
    initialLocation: location,
  );
  return api;
}

void main() {
  group('guards', () {
    testWidgets('signed out at /home -> login with from', (t) async {
      await pumpApp(t, initialLocation: '/home');
      expect(currentLocation(t), '/login?from=%2Fhome');
      expect(find.byType(LoginPage), findsOneWidget);
    });

    for (final path in ['/login', '/register', '/forgot-password']) {
      testWidgets('signed in at $path -> /home', (t) async {
        await _pumpSignedIn(t, path);
        expect(currentLocation(t), '/home');
        expect(find.byType(ClientHomePage), findsOneWidget);
      });
    }

    testWidgets('signed in at /login?from=<in-app path> -> from', (t) async {
      await _pumpSignedIn(t, '/login?from=%2Fjoin%2Fabc');
      expect(currentLocation(t), '/join/abc');
    });

    testWidgets('signed in at /login?from=<external> -> /home', (t) async {
      await _pumpSignedIn(t, '/login?from=https%3A%2F%2Fevil.com');
      expect(currentLocation(t), '/home');
    });

    testWidgets('/ -> /login signed out', (t) async {
      await pumpApp(t, initialLocation: '/');
      expect(currentLocation(t), '/login');
    });

    testWidgets('/ -> /home signed in', (t) async {
      await _pumpSignedIn(t, '/');
      expect(currentLocation(t), '/home');
    });

    testWidgets('unknown route -> /login signed out', (t) async {
      await pumpApp(t, initialLocation: '/nope');
      expect(currentLocation(t), '/login');
    });

    testWidgets('unknown route -> /home signed in', (t) async {
      await _pumpSignedIn(t, '/nope/deeper');
      expect(currentLocation(t), '/home');
    });

    testWidgets('/loading when known -> its target, never loops', (t) async {
      await pumpApp(t, initialLocation: '/loading?to=%2Floading');
      expect(currentLocation(t), '/login');
    });

    testWidgets('/loading with an external target -> /', (t) async {
      await _pumpSignedIn(t, '/loading?to=%2F%2Fevil.com');
      expect(currentLocation(t), '/home');
    });

    const anyone = {'/reset-password?token=x': 'Set a new password'};
    anyone.forEach((location, name) {
      testWidgets('$location reachable signed out', (t) async {
        await pumpApp(t, initialLocation: location);
        expect(currentLocation(t), location);
        expect(find.text(name), findsOneWidget);
      });

      testWidgets('$location reachable signed in', (t) async {
        await _pumpSignedIn(t, location);
        expect(currentLocation(t), location);
        expect(find.text(name), findsOneWidget);
      });
    });

    testWidgets('/verify-email?token=x reachable signed out', (t) async {
      final api = FakeApi();
      api.on('POST', '/auth/verify-email', (_) => FakeResponse.empty(204));
      await pumpApp(t, api: api, initialLocation: '/verify-email?token=x');
      expect(currentLocation(t), '/verify-email?token=x');
      expect(find.text('Email confirmed'), findsOneWidget);
    });

    testWidgets('/verify-email?token=x reachable signed in', (t) async {
      final api = FakeApi();
      api.on('POST', '/auth/verify-email', (_) => FakeResponse.empty(204));
      api.on('GET', '/me', (_) => FakeResponse.json(200, userJson()));
      await pumpApp(
        t,
        api: api,
        store: await _signedInStore(api),
        initialLocation: '/verify-email?token=x',
      );
      expect(currentLocation(t), '/verify-email?token=x');
      expect(find.text('Email confirmed'), findsOneWidget);
    });

    testWidgets('/join/abc reachable signed out', (t) async {
      final api = FakeApi();
      api.on(
        'GET',
        '/invites/abc',
        (_) => FakeResponse.problem(404, 'INVITE_NOT_FOUND'),
      );
      await pumpApp(t, api: api, initialLocation: '/join/abc');
      expect(currentLocation(t), '/join/abc');
      expect(find.text("We couldn't find this invite"), findsOneWidget);
    });

    testWidgets('/join/abc reachable signed in', (t) async {
      await _pumpSignedIn(t, '/join/abc');
      expect(currentLocation(t), '/join/abc');
      expect(find.text("You're signed in as ana@example.ro"), findsOneWidget);
    });

    testWidgets('signing out on /home -> login (router follows auth)', (
      t,
    ) async {
      final api = await _pumpSignedIn(t, '/home');
      api.on('POST', '/auth/logout', (_) => FakeResponse.empty(204));
      final router = appContainer(t).read(routerProvider);

      // Not awaited directly: Dio needs (fake) time to pass, i.e. pumps.
      final done = appContainer(t)
          .read(authControllerProvider.notifier)
          .logout();
      await t.pumpAndSettle();
      await done;
      expect(currentLocation(t), '/login?from=%2Fhome');
      // Created once: auth changes refresh it, never rebuild it.
      expect(appContainer(t).read(routerProvider), same(router));
    });
  });

  group('/confirm-email-change', () {
    const link = '/confirm-email-change?token=x';
    String? go(AuthState auth) => authRedirect(auth, Uri.parse(link));

    test('is open signed out', () => expect(go(const SignedOut()), isNull));

    for (final role in ['CLIENT', 'COACH', 'ADMIN']) {
      for (final consentRequired in [false, true]) {
        test('is open to a $role (consent required: $consentRequired)', () {
          final user = userJson(role: role, consentRequired: consentRequired);
          expect(go(SignedIn(UserResponse.fromJson(user))), isNull);
        });
      }
    }
  });

  group('admin area', () {
    AuthState signedIn(String role) =>
        SignedIn(UserResponse.fromJson(userJson(role: role)));
    String? go(String role, String path) =>
        authRedirect(signedIn(role), Uri.parse(path));

    const adminPaths = [
      '/admin',
      '/admin/coaches',
      '/admin/clients',
      '/admin/security',
      '/admin/users/u1',
    ];

    test('ADMIN at /home, / and every coach or client page -> /admin', () {
      for (final path in [
        '/home',
        '/profile',
        '/workouts',
        '/workouts/w1',
        '/progress',
        '/reviews',
        '/tasks',
        '/meals',
        '/meals/foods',
        '/messages',
        '/messages/past',
        '/messages/x',
        '/notifications',
        '/coach/notifications',
        '/coach/dashboard',
        '/coach/clients',
        '/coach/clients/c1',
        '/coach/clients/c1/meals',
        '/coach/workouts',
        '/coach/workouts/library/new',
        '/coach/workouts/calendar',
        '/coach/workouts/plans/p1',
        '/coach/workouts/exercises',
        '/coach/nutrition',
        '/coach/nutrition/foods',
        '/coach/nutrition/recipes/r1',
        '/coach/nutrition/meal-plans',
        '/coach/messages',
        '/coach/messages/x',
      ]) {
        expect(go('ADMIN', path), '/admin', reason: path);
      }
      expect(go('ADMIN', '/'), '/home'); // and from there to /admin
      expect(go('ADMIN', '/consent'), '/home');
    });

    test('ADMIN stays on admin and public pages', () {
      for (final path in [
        ...adminPaths,
        '/terms',
        '/privacy',
        '/join/abc',
        '/verify-email',
        '/reset-password',
      ]) {
        expect(go('ADMIN', path), isNull, reason: path);
      }
    });

    test('COACH at an admin page -> /coach/dashboard', () {
      for (final path in adminPaths) {
        expect(go('COACH', path), '/coach/dashboard', reason: path);
      }
    });

    test('CLIENT at an admin page -> /home', () {
      for (final path in adminPaths) {
        expect(go('CLIENT', path), '/home', reason: path);
      }
    });

    testWidgets('ADMIN at / ends on /admin, inside the shell', (t) async {
      await _pumpSignedIn(t, '/', role: 'ADMIN');
      expect(currentLocation(t), '/admin');
      expect(find.byType(AdminShell), findsOneWidget);
      expect(find.byType(ClientShell), findsNothing);
    });

    testWidgets('/admin/unknown -> /admin for an admin', (t) async {
      await _pumpSignedIn(t, '/admin/unknown', role: 'ADMIN');
      expect(currentLocation(t), '/admin');
    });

    testWidgets('/admin/security is inside the admin shell', (t) async {
      await _pumpSignedIn(t, '/admin/security', role: 'ADMIN');
      expect(currentLocation(t), '/admin/security');
      expect(find.byType(AdminShell), findsOneWidget);
      expect(find.byType(AdminSecurityPage), findsOneWidget);
    });

    testWidgets('signed out at /admin/users/u1 -> login, and back there '
        'after signing in', (t) async {
      final api = FakeApi();
      api.on(
        'POST',
        '/auth/login',
        (_) => FakeResponse.json(
          200,
          tokenJson(
            now: testNow,
            user: userJson(role: 'ADMIN', status: 'ACTIVE'),
          ),
        ),
      );
      api.on(
        'GET',
        '/admin/users/u1',
        (_) => FakeResponse.json(200, adminUserJson()),
      );
      await pumpApp(t, api: api, initialLocation: '/admin/users/u1');
      expect(currentLocation(t), '/login?from=%2Fadmin%2Fusers%2Fu1');

      await t.enterText(find.byType(TextFormField).at(0), 'ana@example.ro');
      await t.enterText(find.byType(TextFormField).at(1), 'secret-password');
      await t.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await t.pumpAndSettle();
      expect(currentLocation(t), '/admin/users/u1');
      expect(find.byType(AdminShell), findsOneWidget);
    });
  });

  group('client area', () {
    testWidgets('clientHomeInShell', (t) async {
      await _pumpSignedIn(t, '/home');
      expect(find.byType(ClientShell), findsOneWidget);
      expect(find.byType(ClientHomePage), findsOneWidget);
    });

    testWidgets('profile sits inside the shell', (t) async {
      await _pumpSignedIn(
        t,
        '/profile',
        setup: (api) {
          const own = '/clients/11111111-1111-1111-1111-111111111111';
          api.on(
            'GET',
            own,
            (_) => FakeResponse.json(200, clientSummaryJson()),
          );
          api.on(
            'GET',
            '$own/health-notes',
            (_) => FakeResponse.json(200, <Object>[]),
          );
          api.on(
            'GET',
            '$own/goals',
            (_) => FakeResponse.json(200, <Object>[]),
          );
          api.on(
            'GET',
            '$own/measurements',
            (_) => FakeResponse.json(200, measurementListJson([])),
          );
        },
      );
      expect(find.byType(ClientShell), findsOneWidget);
    });

    for (final path in ['/workouts', '/workouts/w1']) {
      testWidgets('client can open $path', (t) async {
        await _pumpSignedIn(t, path);
        expect(currentLocation(t), path);
        expect(find.byType(ClientShell), findsOneWidget);
      });
    }

    testWidgets('history tab keeps its query', (t) async {
      await _pumpSignedIn(t, '/workouts?tab=history');
      expect(currentLocation(t), '/workouts?tab=history');
    });

    testWidgets('unknown paths under workouts go to the start', (t) async {
      await _pumpSignedIn(t, '/workouts/a/b');
      expect(currentLocation(t), '/home');
    });

    for (final role in ['COACH', 'ADMIN']) {
      testWidgets('coachRedirectedFromWorkouts ($role)', (t) async {
        await _pumpSignedIn(t, '/workouts', role: role);
        expect(
          currentLocation(t),
          role == 'COACH' ? '/coach/dashboard' : '/admin',
        );
      });

      testWidgets('$role at /workouts/w1 is redirected', (t) async {
        await _pumpSignedIn(t, '/workouts/w1', role: role);
        expect(
          currentLocation(t),
          role == 'COACH' ? '/coach/dashboard' : '/admin',
        );
      });
    }

    testWidgets('coachCannotOpenClientProgressRoute', (t) async {
      await _pumpSignedIn(t, '/progress', role: 'COACH');
      expect(currentLocation(t), '/coach/dashboard');
    });

    testWidgets('signedOutWorkoutsGoesToLogin', (t) async {
      await pumpApp(t, initialLocation: '/workouts');
      expect(currentLocation(t), '/login?from=%2Fworkouts');
    });

    testWidgets('signed-out workout detail goes to login', (t) async {
      await pumpApp(t, initialLocation: '/workouts/w1');
      expect(currentLocation(t), '/login?from=%2Fworkouts%2Fw1');
    });
  });

  group('coach area', () {
    for (final path in ['/', '/home', '/login']) {
      testWidgets('coach signed in at $path -> /coach/dashboard', (t) async {
        await _pumpSignedIn(t, path, role: 'COACH');
        expect(currentLocation(t), '/coach/dashboard');
        expect(find.byType(CoachDashboardPage), findsOneWidget);
      });
    }

    testWidgets('coach can open the clients list directly', (t) async {
      await _pumpSignedIn(t, '/coach/clients', role: 'COACH');
      expect(currentLocation(t), '/coach/clients');
      expect(find.byType(ClientsPage), findsOneWidget);
    });

    testWidgets('signed out at /coach/dashboard -> login with from', (t) async {
      await pumpApp(t, initialLocation: '/coach/dashboard');
      expect(currentLocation(t), '/login?from=%2Fcoach%2Fdashboard');
    });

    testWidgets('bookingFromDashboardBackReturnsToDashboard', (t) async {
      final location = Routes.coachBooking('w1', fromDashboard: true);
      expect(location, '/coach/workouts/calendar/w1?from=dashboard');
      await _pumpSignedIn(
        t,
        location,
        role: 'COACH',
        setup: (api) => api.on(
          'GET',
          '/coach/scheduled-workouts/w1',
          (_) => FakeResponse.json(200, scheduledWorkoutJson(id: 'w1')),
        ),
      );
      expect(currentLocation(t), location);
      final editor = t.widget<WorkoutEditorPage>(
        find.byType(WorkoutEditorPage),
      );
      expect(
        (editor.target as BookingTarget).back,
        Uri.parse('/coach/dashboard'),
      );
    });

    testWidgets('coach deep link keeps the list query', (t) async {
      await _pumpSignedIn(t, '/coach/clients?status=invited', role: 'COACH');
      expect(currentLocation(t), '/coach/clients?status=invited');
    });

    for (final path in [
      '/coach/workouts/exercises/abc',
      '/coach/workouts/exercises/abc/edit',
      '/coach/workouts/exercises/new',
      '/coach/workouts/exercises?muscle=chest',
    ]) {
      testWidgets('coach can open $path directly', (t) async {
        await _pumpSignedIn(t, path, role: 'COACH');
        expect(currentLocation(t), path);
      });
    }

    testWidgets('/coach/workouts goes to the workout library', (t) async {
      await _pumpSignedIn(t, '/coach/workouts', role: 'COACH');
      expect(currentLocation(t), '/coach/workouts/library');
    });

    for (final path in [
      '/coach/workouts/library',
      '/coach/workouts/library/new',
      '/coach/workouts/library/w1',
      '/coach/workouts/library?q=push&page=2',
    ]) {
      testWidgets('coach can open $path directly', (t) async {
        await _pumpSignedIn(t, path, role: 'COACH');
        expect(currentLocation(t), path);
      });
    }

    testWidgets('signed-out deep link to a workout asks for login', (t) async {
      await pumpApp(t, initialLocation: '/coach/workouts/library/w1');
      expect(
        currentLocation(t),
        '/login?from=%2Fcoach%2Fworkouts%2Flibrary%2Fw1',
      );
    });

    for (final path in [
      '/coach/workouts/plans',
      '/coach/workouts/plans?q=strength&page=2',
      '/coach/workouts/plans/x',
      '/coach/workouts/plans/x/workouts/y',
    ]) {
      testWidgets('coach can open $path directly', (t) async {
        await _pumpSignedIn(t, path, role: 'COACH');
        expect(currentLocation(t), path);
      });
    }

    testWidgets('unknown paths under plans go to the start', (t) async {
      await _pumpSignedIn(t, '/coach/workouts/plans/x/y', role: 'COACH');
      expect(currentLocation(t), '/coach/dashboard');
    });

    testWidgets('clients are kept out of workout routes', (t) async {
      await _pumpSignedIn(t, '/coach/workouts/library/w1');
      expect(currentLocation(t), '/home');
    });

    testWidgets('unknown paths under the library go to the start', (t) async {
      await _pumpSignedIn(t, '/coach/workouts/library/a/b', role: 'COACH');
      expect(currentLocation(t), '/coach/dashboard');
    });

    testWidgets('signed-out deep link to an exercise asks for login', (
      t,
    ) async {
      await pumpApp(t, initialLocation: '/coach/workouts/exercises/abc');
      expect(
        currentLocation(t),
        '/login?from=%2Fcoach%2Fworkouts%2Fexercises%2Fabc',
      );
    });

    for (final path in [
      '/coach/nutrition/recipes/new',
      '/coach/nutrition/recipes/r1',
    ]) {
      testWidgets('coach can open $path directly', (t) async {
        await _pumpSignedIn(t, path, role: 'COACH');
        expect(currentLocation(t), path);
      });

      testWidgets('signed-out deep link to $path asks for login', (t) async {
        await pumpApp(t, initialLocation: path);
        expect(currentLocation(t), '/login?from=${Uri.encodeComponent(path)}');
      });

      testWidgets('clients are kept out of $path', (t) async {
        await _pumpSignedIn(t, path);
        expect(currentLocation(t), '/home');
      });
    }

    testWidgets('clients are kept out of exercise routes', (t) async {
      await _pumpSignedIn(t, '/coach/workouts/exercises/abc');
      expect(currentLocation(t), '/home');
    });

    testWidgets('unknown paths under exercises go to the start', (t) async {
      await _pumpSignedIn(t, '/coach/workouts/exercises/a/b', role: 'COACH');
      expect(currentLocation(t), '/coach/dashboard');
    });

    for (final role in ['CLIENT', 'ADMIN']) {
      testWidgets('$role at /coach/clients leaves for their home', (t) async {
        final api = await _pumpSignedIn(t, '/coach/clients', role: role);
        expect(currentLocation(t), role == 'CLIENT' ? '/home' : '/admin');
        expect(api.count('GET', '/coach/clients'), 0);
      });

      testWidgets('$role at /coach/dashboard leaves for their home', (t) async {
        final api = await _pumpSignedIn(t, '/coach/dashboard', role: role);
        expect(currentLocation(t), role == 'CLIENT' ? '/home' : '/admin');
        expect(api.count('GET', '/coach/dashboard'), 0);
      });
    }

    testWidgets('signed out at /coach/clients -> login with from', (t) async {
      await pumpApp(t, initialLocation: '/coach/clients?q=ana');
      expect(currentLocation(t), '/login?from=%2Fcoach%2Fclients%3Fq%3Dana');
    });
  });

  group('coach client page', () {
    for (final role in ['CLIENT', 'ADMIN']) {
      testWidgets('$role at /coach/clients/c1 leaves for their home', (
        t,
      ) async {
        await _pumpSignedIn(t, '/coach/clients/c1', role: role);
        expect(currentLocation(t), role == 'CLIENT' ? '/home' : '/admin');
      });
    }

    testWidgets('coach can open /coach/clients/c1/meals directly', (t) async {
      await _pumpSignedIn(
        t,
        '/coach/clients/c1/meals?date=2026-11-04',
        role: 'COACH',
        setup: (api) {
          clientRoutes(api);
          api.on(
            'GET',
            '/clients/c1/meal-days',
            (_) => FakeResponse.json(200, mealDayRangeJson()),
          );
          onDiaryRange(api, 'c1');
          api.on(
            'GET',
            '/clients/c1/diary/2026-11-04',
            (_) => FakeResponse.json(
              200,
              diaryDayJson(date: '2026-11-04', loggable: false),
            ),
          );
        },
      );
      expect(currentLocation(t), '/coach/clients/c1/meals?date=2026-11-04');
      expect(find.byType(CoachClientMealsPage), findsOneWidget);
    });

    testWidgets('a client at /coach/clients/c1/meals -> /home', (t) async {
      await _pumpSignedIn(t, '/coach/clients/c1/meals');
      expect(currentLocation(t), '/home');
    });

    testWidgets('signed out at /coach/clients/c1 -> login with from', (
      t,
    ) async {
      await pumpApp(t, initialLocation: '/coach/clients/c1');
      expect(currentLocation(t), '/login?from=%2Fcoach%2Fclients%2Fc1');
    });
  });

  group('calendar page', () {
    const path = '/coach/workouts/calendar?date=2026-11-04';

    testWidgets('CLIENT at the calendar -> /home', (t) async {
      await _pumpSignedIn(t, path, role: 'CLIENT');
      expect(currentLocation(t), '/home');
    });

    testWidgets('COACH stays on the calendar', (t) async {
      await _pumpSignedIn(t, path, role: 'COACH');
      expect(currentLocation(t), path);
    });

    testWidgets('signed out -> login with from', (t) async {
      await pumpApp(t, initialLocation: path);
      expect(currentLocation(t), '/login?from=${Uri.encodeComponent(path)}');
    });
  });

  group('coach messages', () {
    for (final path in ['/coach/messages', '/coach/messages/conv1']) {
      testWidgets('CLIENT at $path -> /home', (t) async {
        await _pumpSignedIn(t, path, role: 'CLIENT');
        expect(currentLocation(t), '/home');
      });

      testWidgets('COACH stays on $path', (t) async {
        await _pumpSignedIn(t, path, role: 'COACH');
        expect(currentLocation(t), path);
      });

      testWidgets('signed out at $path -> login with from', (t) async {
        await pumpApp(t, initialLocation: path);
        expect(currentLocation(t), '/login?from=${Uri.encodeComponent(path)}');
      });
    }
  });

  group('client messages', () {
    for (final path in ['/messages', '/messages/past', '/messages/conv1']) {
      testWidgets('CLIENT stays on $path', (t) async {
        await _pumpSignedIn(t, path, role: 'CLIENT');
        expect(currentLocation(t), path);
      });

      testWidgets('COACH at $path -> /coach/dashboard', (t) async {
        await _pumpSignedIn(t, path, role: 'COACH');
        expect(currentLocation(t), '/coach/dashboard');
      });

      testWidgets('ADMIN at $path -> /admin', (t) async {
        await _pumpSignedIn(t, path, role: 'ADMIN');
        expect(currentLocation(t), '/admin');
      });

      testWidgets('signed out at $path -> login with from', (t) async {
        await pumpApp(t, initialLocation: path);
        expect(currentLocation(t), '/login?from=${Uri.encodeComponent(path)}');
      });
    }

    testWidgets('/messages/a/b is unknown -> /home', (t) async {
      await _pumpSignedIn(t, '/messages/a/b', role: 'CLIENT');
      expect(currentLocation(t), '/home');
    });
  });

  group('notifications', () {
    testWidgets('CLIENT stays on /tasks', (t) async {
      await _pumpSignedIn(t, '/tasks');
      expect(currentLocation(t), '/tasks');
      expect(find.byType(TasksPage), findsOneWidget);
      expect(find.byType(ClientShell), findsOneWidget);
    });

    testWidgets('COACH at /tasks -> /coach/dashboard', (t) async {
      await _pumpSignedIn(t, '/tasks', role: 'COACH');
      expect(currentLocation(t), '/coach/dashboard');
    });

    testWidgets('ADMIN at /tasks -> /admin', (t) async {
      await _pumpSignedIn(t, '/tasks', role: 'ADMIN');
      expect(currentLocation(t), '/admin');
    });

    testWidgets('signed out at /tasks -> login with from', (t) async {
      await pumpApp(t, initialLocation: '/tasks');
      expect(currentLocation(t), '/login?from=%2Ftasks');
    });

    testWidgets('COACH stays on /coach/clients/c1/tasks', (t) async {
      await _pumpSignedIn(
        t,
        '/coach/clients/c1/tasks',
        role: 'COACH',
        setup: clientRoutes,
      );
      expect(currentLocation(t), '/coach/clients/c1/tasks');
      expect(find.byType(TasksPage), findsOneWidget);
    });

    testWidgets('CLIENT at /coach/clients/c1/tasks -> /home', (t) async {
      await _pumpSignedIn(t, '/coach/clients/c1/tasks');
      expect(currentLocation(t), '/home');
    });

    testWidgets('CLIENT stays on /notifications', (t) async {
      await _pumpSignedIn(t, '/notifications');
      expect(currentLocation(t), '/notifications');
    });

    testWidgets('COACH at /notifications -> /coach/notifications', (t) async {
      await _pumpSignedIn(t, '/notifications', role: 'COACH');
      expect(currentLocation(t), '/coach/notifications');
    });

    testWidgets('ADMIN at /notifications -> /admin', (t) async {
      await _pumpSignedIn(t, '/notifications', role: 'ADMIN');
      expect(currentLocation(t), '/admin');
    });

    testWidgets('COACH stays on /coach/notifications', (t) async {
      await _pumpSignedIn(t, '/coach/notifications', role: 'COACH');
      expect(currentLocation(t), '/coach/notifications');
    });

    testWidgets('CLIENT at /coach/notifications -> /home', (t) async {
      await _pumpSignedIn(t, '/coach/notifications');
      expect(currentLocation(t), '/home');
    });

    for (final path in ['/notifications', '/coach/notifications']) {
      testWidgets('signed out at $path -> login with from', (t) async {
        await pumpApp(t, initialLocation: path);
        expect(currentLocation(t), '/login?from=${Uri.encodeComponent(path)}');
      });
    }
  });

  group('own profile', () {
    testWidgets('coach at /profile -> /coach/profile', (t) async {
      await _pumpSignedIn(t, '/profile', role: 'COACH');
      expect(currentLocation(t), '/coach/profile');
    });

    for (final (role, target) in [
      ('COACH', '/coach/profile'),
      ('CLIENT', '/home'),
      ('ADMIN', '/admin'),
    ]) {
      testWidgets('$role at /coach/profile -> $target', (t) async {
        await _pumpSignedIn(t, '/coach/profile', role: role);
        expect(currentLocation(t), target);
      });
    }

    testWidgets('signed out at /coach/profile -> login with from', (t) async {
      await pumpApp(t, initialLocation: '/coach/profile');
      expect(currentLocation(t), '/login?from=%2Fcoach%2Fprofile');
    });

    testWidgets('admin at /profile -> /admin', (t) async {
      await _pumpSignedIn(t, '/profile', role: 'ADMIN');
      expect(currentLocation(t), '/admin');
    });

    testWidgets('signed out at /profile -> login with from', (t) async {
      await pumpApp(t, initialLocation: '/profile');
      expect(currentLocation(t), '/login?from=%2Fprofile');
    });
  });

  group('splash', () {
    testWidgets('pending start shows splash, then the requested page', (
      t,
    ) async {
      final api = FakeApi();
      final store = MemoryTokenStore();
      await store.write('r1', testNow.add(const Duration(days: 10)));
      final refresh = Completer<FakeResponse>();
      api.on('POST', '/auth/refresh', (_) => refresh.future);

      await pumpApp(t, api: api, store: store, initialLocation: '/home');
      expect(currentLocation(t), '/loading?to=%2Fhome');
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      refresh.complete(FakeResponse.json(200, tokenJson(now: testNow)));
      await settleAuth(t);
      expect(currentLocation(t), '/home');
      expect(find.byType(ClientHomePage), findsOneWidget);
    });

    testWidgets('unreachable start shows retry; retry recovers', (t) async {
      final api = FakeApi();
      final store = MemoryTokenStore();
      await store.write('r1', testNow.add(const Duration(days: 10)));
      api.on('POST', '/auth/refresh', (_) => FakeResponse.networkError());

      await pumpApp(t, api: api, store: store, initialLocation: '/home');
      expect(currentLocation(t), '/loading?to=%2Fhome');
      expect(find.text("Can't reach the server"), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      api.on(
        'POST',
        '/auth/refresh',
        (_) => FakeResponse.json(200, tokenJson(now: testNow)),
      );
      await t.tap(find.text('Retry'));
      await t.pumpAndSettle();
      expect(currentLocation(t), '/home');
      expect(api.count('POST', '/auth/refresh'), 2);
    });
  });

  testWidgets('language switch changes the login title and back', (t) async {
    await pumpApp(t, initialLocation: '/login');
    expect(find.text('Sign in'), findsNWidgets(2));

    await t.tap(find.text('RO'));
    await t.pumpAndSettle();
    expect(find.text('Sign in'), findsNothing);
    expect(find.text('Conectează-te'), findsNWidgets(2));

    await t.tap(find.text('EN'));
    await t.pumpAndSettle();
    expect(find.text('Sign in'), findsNWidgets(2));
  });

  group('safeFrom', () {
    test('accepts in-app paths', () {
      expect(safeFrom('/home'), '/home');
      expect(safeFrom('/join/abc?x=1'), '/join/abc?x=1');
    });

    test('rejects anything else', () {
      for (final bad in [
        null,
        '',
        'home',
        '//evil.com',
        '/\\evil.com',
        'https://evil.com',
        'javascript:alert(1)',
      ]) {
        expect(safeFrom(bad), isNull, reason: '$bad');
      }
    });
  });
}
