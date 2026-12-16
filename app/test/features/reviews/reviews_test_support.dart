import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

/// The signed-in fixture user's id (`userJson`).
const me = '11111111-1111-1111-1111-111111111111';

/// The signed-in coach as a review author.
Map<String, dynamic> meAuthor() => authorJson(id: me, firstName: 'Ana');

/// Answers every `GET /clients/c1/weekly-reviews` (latest, recent and the
/// page) from [items], or with [page] when given.
void reviewsRoute(
  FakeApi api, {
  List<Map<String, dynamic>> items = const [],
  String currentWeekStart = '2026-12-14',
  String? firstWeekStart = '2026-11-02',
  FakeHandler? page,
}) {
  api.on(
    'GET',
    '/clients/c1/weekly-reviews',
    page ??
        (r) {
          final size = int.parse('${r.queryParameters['size'] ?? 20}');
          return FakeResponse.json(
            200,
            weeklyReviewPageJson(
              items: items.take(size).toList(),
              size: size,
              totalItems: items.length,
              totalPages: items.isEmpty ? 0 : (items.length / size).ceil(),
              currentWeekStart: currentWeekStart,
              firstWeekStart: firstWeekStart,
            ),
          );
        },
  );
}

/// The week dropdown of the open review dialog.
Finder get weekDropdown =>
    find.byWidgetPredicate((w) => w is DropdownButtonFormField<DateTime>);

/// Opens the week dropdown and picks the item labelled [label].
Future<void> pickWeek(WidgetTester t, String label) async {
  await t.tap(weekDropdown);
  await t.pumpAndSettle();
  await t.tap(find.text(label).last);
  await t.pumpAndSettle();
}

Finder get saveButton => find.widgetWithText(FilledButton, 'Save');

Finder get messageField => find.byWidgetPredicate(
  (w) => w is TextField && w.decoration?.labelText == 'Message',
);
