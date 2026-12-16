import 'package:ana_fit_lab/features/reviews/review_widgets.dart';
import 'package:ana_fit_lab/features/reviews/weekly_reviews_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../client_profile/client_test_support.dart';
import 'reviews_test_support.dart';

Finder _inCard(Finder f) =>
    find.descendant(of: find.byType(WeeklyReviewsCard), matching: f);

void main() {
  testWidgets('emptyShowsNoReviewsAndWriteButton', (t) async {
    await openClient(t);
    expect(_inCard(find.text('Weekly reviews')), findsOneWidget);
    expect(_inCard(find.text('No reviews yet')), findsOneWidget);
    expect(_inCard(find.text('Write review')), findsOneWidget);
    expect(_inCard(find.text('See all')), findsOneWidget);
  });

  testWidgets('latestShowsWeekStarsMessage', (t) async {
    final long = List.filled(200, 'steady').join(' ');
    await openClient(
      t,
      more: (api) => reviewsRoute(
        api,
        items: [weeklyReviewJson(rating: 4, message: long, coach: meAuthor())],
      ),
    );
    expect(_inCard(find.text('7–13 Dec')), findsOneWidget);
    expect(t.widget<ReviewStars>(_inCard(find.byType(ReviewStars))).rating, 4);
    final message = t.widget<Text>(_inCard(find.text(long)));
    expect(message.maxLines, 3);
    expect(message.overflow, TextOverflow.ellipsis);
    // My own review: no coach name.
    expect(_inCard(find.textContaining('By ')), findsNothing);
    expect(
      _inCard(find.byWidgetPredicate((w) => w is PopupMenuButton)),
      findsNothing,
    );
  });

  testWidgets('otherCoachNameShown', (t) async {
    await openClient(
      t,
      more: (api) => reviewsRoute(
        api,
        items: [
          weeklyReviewJson(
            canEdit: false,
            coach: authorJson(id: 'c-old', firstName: 'Ion', lastName: 'Rus'),
          ),
        ],
      ),
    );
    expect(_inCard(find.text('By Ion Rus')), findsOneWidget);
  });

  testWidgets('noWriteButtonWhenPaused', (t) async {
    await openClient(
      t,
      summary: clientSummaryJson(relationshipStatus: 'PAUSED', canWrite: false),
    );
    expect(_inCard(find.text('No reviews yet')), findsOneWidget);
    expect(_inCard(find.text('Write review')), findsNothing);
    expect(_inCard(find.text('See all')), findsOneWidget);
  });

  testWidgets('seeAllOpensReviewsPage', (t) async {
    await openClient(t);
    await t.tap(_inCard(find.text('See all')));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/clients/c1/reviews');
    expect(find.byType(ReviewTile), findsNothing);
    expect(find.text('No reviews yet'), findsOneWidget);
  });
}
