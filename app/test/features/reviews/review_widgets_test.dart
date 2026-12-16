import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/reviews/review_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';
import '../../support/widget_harness.dart';

WeeklyReview _review({String message = 'Great week.'}) =>
    WeeklyReview.fromJson(weeklyReviewJson(message: message));

void main() {
  testWidgets('reviewTileShowsCoachOnlyWhenAsked', (t) async {
    await pumpWidgetInApp(t, ReviewTile(review: _review(), showCoach: true));
    expect(find.text('By Ana Pop'), findsOneWidget);
    expect(find.text('Great week.'), findsOneWidget);
    expect(find.text('7–13 Dec'), findsOneWidget);

    await pumpWidgetInApp(t, ReviewTile(review: _review()));
    expect(find.text('By Ana Pop'), findsNothing);
  });

  testWidgets('reviewTileMenuOnlyWithCallbacks', (t) async {
    await pumpWidgetInApp(t, ReviewTile(review: _review()));
    expect(find.byWidgetPredicate((w) => w is PopupMenuButton), findsNothing);

    var edited = false;
    await pumpWidgetInApp(
      t,
      ReviewTile(
        review: _review(),
        onEdit: () => edited = true,
        onDelete: () {},
      ),
    );
    expect(find.byWidgetPredicate((w) => w is PopupMenuButton), findsOneWidget);
    await t.tap(find.byWidgetPredicate((w) => w is PopupMenuButton));
    await t.pumpAndSettle();
    await t.tap(find.text('Edit review'));
    await t.pumpAndSettle();
    expect(edited, isTrue);
  });

  testWidgets('starPickerReportsTap', (t) async {
    int? value;
    await pumpWidgetInApp(t, StarPicker(value: 2, onChanged: (v) => value = v));
    final stars = find.byType(IconButton);
    expect(stars, findsNWidgets(5));
    expect(t.getSize(stars.first), const Size(48, 48));
    await t.tap(stars.at(3));
    expect(value, 4);
  });

  testWidgets('reviewStarsHasSemanticsLabel', (t) async {
    await pumpWidgetInApp(t, const ReviewStars(rating: 4));
    expect(find.bySemanticsLabel('4 of 5'), findsOneWidget);
  });

  testWidgets('reviewTileLongMessageWrapsAt390', (t) async {
    await pumpWidgetInApp(
      t,
      SingleChildScrollView(
        child: ReviewTile(
          review: _review(message: List.filled(300, 'wordy').join(' ')),
          showCoach: true,
          onEdit: () {},
          onDelete: () {},
        ),
      ),
      size: const Size(390, 800),
    );
    expect(t.takeException(), isNull);
    expect(t.getSize(find.byType(ReviewTile)).width, lessThanOrEqualTo(390));
  });
}
