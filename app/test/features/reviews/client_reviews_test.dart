import 'package:ana_fit_lab/features/reviews/review_widgets.dart';
import 'package:ana_fit_lab/features/reviews/weekly_reviews_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/client_app.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../coach/coach_test_support.dart';
import 'reviews_test_support.dart';

const _path = '/clients/$me/weekly-reviews';

void _reviews(FakeApi api, List<Map<String, dynamic>> items) {
  api.on(
    'GET',
    _path,
    (r) => FakeResponse.json(
      200,
      weeklyReviewPageJson(
        items: items,
        totalItems: items.length,
        totalPages: items.isEmpty ? 0 : 1,
      ),
    ),
  );
}

Future<FakeApi> _pump(
  WidgetTester t,
  String location,
  List<Map<String, dynamic>> items,
) => pumpClientApp(
  t,
  location: location,
  size: const Size(800, 2400),
  setup: (api) {
    api.on(
      'GET',
      '/clients/$me/overview',
      (_) => FakeResponse.json(200, clientOverviewJson()),
    );
    _reviews(api, items);
  },
);

void main() {
  testWidgets('homeHidesCardWithoutReviews', (t) async {
    await _pump(t, '/home', const []);
    expect(find.byType(WeeklyReviewsCard), findsOneWidget);
    expect(find.text("Coach's review"), findsNothing);
    expect(find.text('Weekly reviews'), findsNothing);
    expect(find.text('No reviews yet'), findsNothing);
    expect(find.text('See all'), findsNothing);
    expect(t.getSize(find.byType(WeeklyReviewsCard)).height, 0);
  });

  testWidgets('homeShowsLatestReviewWithCoachName', (t) async {
    await _pump(t, '/home', [
      weeklyReviewJson(
        message: 'Nice consistency',
        coach: authorJson(firstName: 'Ana', lastName: 'Pop'),
      ),
    ]);
    expect(find.text("Coach's review"), findsOneWidget);
    expect(find.text('Nice consistency'), findsOneWidget);
    expect(find.text('By Ana Pop'), findsOneWidget);
    expect(find.text('See all'), findsOneWidget);
    expect(find.text('Write review'), findsNothing);
  });

  testWidgets('seeAllOpensReadOnlyList', (t) async {
    await _pump(t, '/home', [weeklyReviewJson(message: 'Nice consistency')]);
    await t.ensureVisible(find.text('See all'));
    await t.tap(find.text('See all'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/reviews');
    expect(find.byType(ReviewTile), findsOneWidget);
    expect(find.text('Nice consistency'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is PopupMenuButton), findsNothing);
    expect(find.text('Write review'), findsNothing);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('coachIsRedirectedAwayFromReviews', (t) async {
    await pumpCoach(t, location: '/reviews');
    expect(currentLocation(t), '/coach/dashboard');
  });
}
