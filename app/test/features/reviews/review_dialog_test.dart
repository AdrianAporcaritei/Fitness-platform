import 'dart:convert';

import 'package:ana_fit_lab/features/reviews/review_widgets.dart';
import 'package:ana_fit_lab/features/reviews/weekly_reviews_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../client_profile/client_test_support.dart';
import 'reviews_test_support.dart';

Map<String, dynamic> _json(Object? data) =>
    jsonDecode(jsonEncode(data)) as Map<String, dynamic>;

Future<void> _openWrite(WidgetTester t) async {
  await t.tap(
    find.descendant(
      of: find.byType(WeeklyReviewsCard),
      matching: find.text('Write review'),
    ),
  );
  await t.pumpAndSettle();
}

/// The week shown in the closed dropdown.
Finder _selectedWeek(String label) =>
    find.descendant(of: weekDropdown, matching: find.text(label));

String _messageText(WidgetTester t) =>
    t.widget<TextField>(messageField).controller!.text;

int _ratingValue(WidgetTester t) =>
    t.widget<StarPicker>(find.byType(StarPicker)).value;

void main() {
  testWidgets('defaultsToLastWeek', (t) async {
    await openClient(
      t,
      more: (api) => reviewsRoute(
        api,
        // Another coach's review of last week does not count.
        items: [weeklyReviewJson(weekStart: '2026-12-07', canEdit: false)],
      ),
    );
    await _openWrite(t);
    expect(find.text('Weekly review'), findsOneWidget);
    expect(_selectedWeek('7–13 Dec'), findsOneWidget);
  });

  testWidgets('defaultsToNewestUnreviewedWhenLastWeekDone', (t) async {
    await openClient(
      t,
      more: (api) => reviewsRoute(
        api,
        items: [
          weeklyReviewJson(id: 'r2', weekStart: '2026-12-14'),
          weeklyReviewJson(id: 'r1', weekStart: '2026-12-07'),
        ],
      ),
    );
    await _openWrite(t);
    expect(_selectedWeek('30 Nov – 6 Dec'), findsOneWidget);
    expect(find.text('Weekly review'), findsOneWidget);
  });

  testWidgets('weeksStopAtRelationshipStart', (t) async {
    await openClient(
      t,
      more: (api) => reviewsRoute(api, firstWeekStart: '2026-11-30'),
    );
    await _openWrite(t);
    await t.tap(weekDropdown);
    await t.pumpAndSettle();
    // Menu items (the selected one also appears in the closed button).
    expect(find.text('14–20 Dec'), findsOneWidget);
    expect(find.text('7–13 Dec'), findsNWidgets(2));
    expect(find.text('30 Nov – 6 Dec'), findsOneWidget);
    expect(find.text('23–29 Nov'), findsNothing);
  });

  testWidgets('relationshipStartedThisWeekDefaultsToCurrentWeek', (t) async {
    await openClient(
      t,
      more: (api) => reviewsRoute(api, firstWeekStart: '2026-12-14'),
    );
    await _openWrite(t);
    expect(_selectedWeek('14–20 Dec'), findsOneWidget);
  });

  testWidgets('saveDisabledUntilValid', (t) async {
    await openClient(t, more: (api) => reviewsRoute(api));
    await _openWrite(t);
    FilledButton save() => t.widget<FilledButton>(saveButton);
    expect(save().onPressed, isNull);
    expect(find.text('0/2000'), findsOneWidget);

    await t.tap(find.byTooltip('4 of 5'));
    await t.pump();
    expect(save().onPressed, isNull);

    await t.enterText(messageField, '   ');
    await t.pump();
    expect(save().onPressed, isNull);

    await t.enterText(messageField, 'Good');
    await t.pump();
    expect(save().onPressed, isNotNull);
    expect(find.text('4/2000'), findsOneWidget);
  });

  testWidgets('createsAndRefreshesCard', (t) async {
    Map<String, dynamic>? sent;
    final items = <Map<String, dynamic>>[];
    await openClient(
      t,
      more: (api) {
        reviewsRoute(api, items: items);
        api.on('POST', '/clients/c1/weekly-reviews', (r) {
          sent = _json(r.data);
          items.add(
            weeklyReviewJson(
              rating: 5,
              message: 'Strong week.',
              coach: meAuthor(),
            ),
          );
          return FakeResponse.json(201, items.single);
        });
      },
    );
    await _openWrite(t);
    await t.tap(find.byTooltip('5 of 5'));
    await t.enterText(messageField, '  Strong week.  ');
    await t.pump();
    await t.tap(saveButton);
    await t.pumpAndSettle();

    expect(sent!['weekStart'], startsWith('2026-12-07'));
    expect(sent!['rating'], 5);
    expect(sent!['message'], 'Strong week.');
    expect(find.byType(Dialog), findsNothing);
    final card = find.byType(WeeklyReviewsCard);
    expect(
      find.descendant(of: card, matching: find.text('Strong week.')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('No reviews yet')),
      findsNothing,
    );
  });

  testWidgets('pickingReviewedWeekEdits', (t) async {
    Map<String, dynamic>? sent;
    final api = await openClient(
      t,
      more: (api) {
        reviewsRoute(
          api,
          items: [
            weeklyReviewJson(
              id: 'r9',
              weekStart: '2026-11-30',
              rating: 3,
              message: 'Old note',
            ),
          ],
        );
        api.on('PUT', '/clients/c1/weekly-reviews/r9', (r) {
          sent = _json(r.data);
          return FakeResponse.json(200, weeklyReviewJson(id: 'r9'));
        });
      },
    );
    await _openWrite(t);
    expect(_selectedWeek('7–13 Dec'), findsOneWidget);
    await t.tap(weekDropdown);
    await t.pumpAndSettle();
    // Reviewed weeks are marked in the menu.
    expect(find.text('reviewed'), findsOneWidget);
    await t.tap(find.text('30 Nov – 6 Dec').last);
    await t.pumpAndSettle();

    expect(find.text('Edit review'), findsOneWidget);
    expect(_messageText(t), 'Old note');
    await t.enterText(messageField, 'Updated note');
    await t.pump();
    await t.tap(saveButton);
    await t.pumpAndSettle();

    expect(sent, {'rating': 3, 'message': 'Updated note'});
    expect(api.count('POST', '/clients/c1/weekly-reviews'), 0);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('conflictSwitchesToEditKeepingInput', (t) async {
    Map<String, dynamic>? put;
    final api = await openClient(
      t,
      more: (api) {
        reviewsRoute(api);
        api.on(
          'POST',
          '/clients/c1/weekly-reviews',
          (_) => FakeResponse.problem(
            409,
            'WEEKLY_REVIEW_EXISTS',
            existingId: 'r7',
          ),
        );
        api.on('PUT', '/clients/c1/weekly-reviews/r7', (r) {
          put = _json(r.data);
          return FakeResponse.json(200, weeklyReviewJson(id: 'r7'));
        });
      },
    );
    await _openWrite(t);
    await t.tap(find.byTooltip('2 of 5'));
    await t.enterText(messageField, 'Typed before the clash');
    await t.pump();
    await t.tap(saveButton);
    await t.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(
      find.text('This week already has your review; you are now editing it.'),
      findsOneWidget,
    );
    expect(find.text('Edit review'), findsOneWidget);
    expect(_messageText(t), 'Typed before the clash');
    expect(_selectedWeek('7–13 Dec'), findsOneWidget);

    await t.tap(saveButton);
    await t.pumpAndSettle();
    expect(put, {'rating': 2, 'message': 'Typed before the clash'});
    expect(api.count('POST', '/clients/c1/weekly-reviews'), 1);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('weekErrorShownInBanner', (t) async {
    await openClient(
      t,
      more: (api) {
        reviewsRoute(api);
        api.on(
          'POST',
          '/clients/c1/weekly-reviews',
          (_) => FakeResponse.problem(400, 'WEEK_BEFORE_RELATIONSHIP'),
        );
      },
    );
    await _openWrite(t);
    await t.tap(find.byTooltip('4 of 5'));
    await t.enterText(messageField, 'Hi');
    await t.pump();
    await t.tap(saveButton);
    await t.pumpAndSettle();
    expect(
      find.text('This week is before you started coaching this client.'),
      findsOneWidget,
    );
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('switchingWeeksKeepsDraft', (t) async {
    await openClient(
      t,
      more: (api) => reviewsRoute(
        api,
        items: [
          weeklyReviewJson(
            id: 'r9',
            weekStart: '2026-11-30',
            rating: 3,
            message: 'Old note',
          ),
        ],
      ),
    );
    await _openWrite(t);
    expect(_selectedWeek('7–13 Dec'), findsOneWidget);
    await t.tap(find.byTooltip('4 of 5'));
    await t.enterText(messageField, 'Draft for last week');
    await t.pump();

    // A reviewed week loads its saved review.
    await pickWeek(t, '30 Nov – 6 Dec');
    expect(find.text('Edit review'), findsOneWidget);
    expect(_messageText(t), 'Old note');
    expect(_ratingValue(t), 3);

    // Back on last week: the draft is restored.
    await pickWeek(t, '7–13 Dec');
    expect(find.text('Weekly review'), findsOneWidget);
    expect(_messageText(t), 'Draft for last week');
    expect(_ratingValue(t), 4);

    // A week without a draft starts empty, and keeps its own draft too.
    await pickWeek(t, '14–20 Dec');
    expect(_messageText(t), '');
    expect(_ratingValue(t), 0);
    await t.enterText(messageField, 'This week');
    await t.pump();
    await pickWeek(t, '7–13 Dec');
    expect(_messageText(t), 'Draft for last week');
    await pickWeek(t, '14–20 Dec');
    expect(_messageText(t), 'This week');
  });
}
