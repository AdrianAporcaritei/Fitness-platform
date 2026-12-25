import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import 'client_test_support.dart';
import '../../support/avatar_finders.dart';

void main() {
  testWidgets('coachSeesOverviewFirst', (t) async {
    await openClient(
      t,
      size: const Size(1280, 2400),
      more: (api) => api.on(
        'GET',
        '/clients/c1/overview',
        (_) => FakeResponse.json(200, clientOverviewJson()),
      ),
    );
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Oat bowl'), findsOneWidget);
    expect(find.text('Start'), findsNothing); // read-only for the coach
    expect(
      t.getTopLeft(find.text('Overview')).dy,
      lessThan(t.getTopLeft(find.text('Profile').first).dy),
    );
  });

  testWidgets('overviewErrorDoesNotHideOtherCards', (t) async {
    await openClient(
      t,
      size: const Size(1280, 2400),
      more: (api) => api.on(
        'GET',
        '/clients/c1/overview',
        (_) => FakeResponse.problem(500, 'INTERNAL_ERROR'),
      ),
    );
    expect(find.text("Couldn't load the overview"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Profile'), findsWidgets);
    expect(find.text('Health notes'), findsOneWidget);
  });

  testWidgets('clientPageShowsReviewsCardAfterOverview', (t) async {
    await openClient(t, size: const Size(1280, 3000));
    final overview = t.getTopLeft(find.text('Overview')).dy;
    final reviews = t.getTopLeft(find.text('Weekly reviews')).dy;
    final profile = t.getTopLeft(find.text('Profile').first).dy;
    expect(overview, lessThan(reviews));
    expect(reviews, lessThan(profile));
  });

  testWidgets('the coach sees the name and email as heading', (t) async {
    await openClient(t);
    expect(find.text('Andrei Popescu'), findsOneWidget);
    expect(find.text('andrei@example.ro'), findsOneWidget);
  });

  testWidgets('header shows the client avatar', (t) async {
    await openClient(t, summary: clientSummaryJson(avatar: 'coach-bear'));
    expect(
      find.descendant(
        of: avatarOf('Andrei Popescu'),
        matching: avatarImage('coach-bear'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('header shows initials without an avatar', (t) async {
    await openClient(t);
    expect(initialsOf('Andrei Popescu', 'AP'), findsOneWidget);
  });
}
