import 'package:ana_fit_lab/features/reviews/review_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../client_profile/client_test_support.dart';
import '../coach/coach_test_support.dart';
import 'reviews_test_support.dart';

/// Signs in as a coach and opens client `c1`'s reviews page.
Future<FakeApi> _openPage(WidgetTester t, {void Function(FakeApi api)? more}) =>
    pumpCoach(
      t,
      location: '/coach/clients/c1/reviews',
      size: const Size(800, 2400),
      setup: (api) {
        clientRoutes(api);
        more?.call(api);
      },
    );

Finder get _menus => find.byWidgetPredicate((w) => w is PopupMenuButton);

void main() {
  testWidgets('pagesNewestFirst', (t) async {
    final pages = <int>[];
    await _openPage(
      t,
      more: (api) => reviewsRoute(
        api,
        page: (r) {
          final page = int.parse('${r.queryParameters['page']}');
          pages.add(page);
          return FakeResponse.json(
            200,
            weeklyReviewPageJson(
              page: page,
              totalItems: 3,
              totalPages: 2,
              items: page == 0
                  ? [
                      weeklyReviewJson(
                        id: 'r3',
                        weekStart: '2026-12-07',
                        message: 'Third',
                      ),
                      weeklyReviewJson(
                        id: 'r2',
                        weekStart: '2026-11-30',
                        message: 'Second',
                      ),
                    ]
                  : [
                      weeklyReviewJson(
                        id: 'r1',
                        weekStart: '2026-11-23',
                        message: 'First',
                      ),
                    ],
            ),
          );
        },
      ),
    );
    expect(find.text('Weekly reviews'), findsOneWidget);
    expect(find.byType(ReviewTile), findsNWidgets(2));
    expect(find.text('First'), findsNothing);
    await t.tap(find.text('Load more'));
    await t.pumpAndSettle();

    expect(pages, [0, 1]);
    final ys = [
      for (final m in ['Third', 'Second', 'First'])
        t.getTopLeft(find.text(m)).dy,
    ];
    expect(ys[0], lessThan(ys[1]));
    expect(ys[1], lessThan(ys[2]));
    expect(find.text('Load more'), findsNothing);
  });

  testWidgets('menuOnlyWhenCanEdit', (t) async {
    await _openPage(
      t,
      more: (api) => reviewsRoute(
        api,
        items: [
          weeklyReviewJson(
            id: 'r2',
            weekStart: '2026-12-07',
            coach: meAuthor(),
          ),
          weeklyReviewJson(
            id: 'r1',
            weekStart: '2026-11-30',
            canEdit: false,
            coach: authorJson(id: 'c-old', firstName: 'Ion', lastName: 'Rus'),
          ),
        ],
      ),
    );
    expect(find.byType(ReviewTile), findsNWidgets(2));
    expect(_menus, findsOneWidget);
    expect(find.text('By Ion Rus'), findsOneWidget);
    expect(find.text('By Ana Pop'), findsNothing);
  });

  testWidgets('deleteAsksThenDeletes', (t) async {
    final items = [weeklyReviewJson(id: 'r1', coach: meAuthor())];
    final api = await _openPage(
      t,
      more: (api) {
        reviewsRoute(api, items: items);
        api.on('DELETE', '/clients/c1/weekly-reviews/r1', (_) {
          items.clear();
          return FakeResponse.empty(204);
        });
      },
    );
    await t.tap(_menus);
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(find.text('Delete review?'), findsOneWidget);

    // Cancel keeps it.
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/clients/c1/weekly-reviews/r1'), 0);

    await t.tap(_menus);
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/clients/c1/weekly-reviews/r1'), 1);
    expect(find.byType(ReviewTile), findsNothing);
    expect(find.text('No reviews yet'), findsOneWidget);
  });

  testWidgets('editFromMenuOpensDialogOnThatReview', (t) async {
    await _openPage(
      t,
      more: (api) => reviewsRoute(
        api,
        items: [
          weeklyReviewJson(
            id: 'r1',
            weekStart: '2026-11-30',
            message: 'Old note',
            coach: meAuthor(),
          ),
        ],
      ),
    );
    await t.tap(_menus);
    await t.pumpAndSettle();
    await t.tap(find.text('Edit review'));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(
      find.descendant(of: weekDropdown, matching: find.text('30 Nov – 6 Dec')),
      findsOneWidget,
    );
    expect(t.widget<TextField>(messageField).controller!.text, 'Old note');
  });

  testWidgets('backGoesToClient', (t) async {
    await _openPage(t, more: (api) => reviewsRoute(api));
    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/clients/c1');
  });

  testWidgets('editingLocksWeek', (t) async {
    await _openPage(
      t,
      more: (api) => reviewsRoute(
        api,
        firstWeekStart: '2026-06-01',
        items: [
          // Older than the picker's 12 weeks.
          weeklyReviewJson(
            id: 'r1',
            weekStart: '2026-08-03',
            message: 'Old note',
            coach: meAuthor(),
          ),
        ],
      ),
    );
    await t.tap(_menus);
    await t.pumpAndSettle();
    await t.tap(find.text('Edit review'));
    await t.pumpAndSettle();
    expect(
      find.descendant(of: weekDropdown, matching: find.text('3–9 Aug')),
      findsOneWidget,
    );
    final dropdown = t.widget<DropdownButton<DateTime>>(
      find.byWidgetPredicate((w) => w is DropdownButton<DateTime>),
    );
    expect(dropdown.onChanged, isNull);
  });

  testWidgets('loadMoreSkipsDuplicates', (t) async {
    await _openPage(
      t,
      more: (api) => reviewsRoute(
        api,
        page: (r) {
          final page = int.parse('${r.queryParameters['page']}');
          // A review written between the two loads shifts r2 onto page 1.
          return FakeResponse.json(
            200,
            weeklyReviewPageJson(
              page: page,
              totalItems: 3,
              totalPages: 2,
              items: page == 0
                  ? [
                      weeklyReviewJson(
                        id: 'r3',
                        weekStart: '2026-12-07',
                        message: 'Third',
                      ),
                      weeklyReviewJson(
                        id: 'r2',
                        weekStart: '2026-11-30',
                        message: 'Second',
                      ),
                    ]
                  : [
                      weeklyReviewJson(
                        id: 'r2',
                        weekStart: '2026-11-30',
                        message: 'Second',
                      ),
                      weeklyReviewJson(
                        id: 'r1',
                        weekStart: '2026-11-23',
                        message: 'First',
                      ),
                    ],
            ),
          );
        },
      ),
    );
    await t.tap(find.text('Load more'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.byType(ReviewTile), findsNWidgets(3));
    expect(find.text('Second'), findsOneWidget);
    expect(find.text('First'), findsOneWidget);
  });
}
