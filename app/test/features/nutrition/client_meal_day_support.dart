import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';

/// Pumps [child] in the app theme and l10n; with [api] it also gets the
/// provider seams.
Future<void> pumpMealDayWidget(
  WidgetTester t,
  Widget child, {
  String locale = 'en',
  Size size = const Size(800, 1200),
  FakeApi? api,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final overrides = await testOverrides(api: api ?? FakeApi());
  await t.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Map<String, dynamic> daySummaryJson(String date, {double kcal = 1800}) => {
  'date': date,
  'planId': 'cp1',
  'totals': {
    'kcal': kcal,
    'proteinG': 100.0,
    'carbsG': 200.0,
    'fatG': 60.0,
    'fibreG': 25.0,
  },
};

Map<String, dynamic> mealDayRangeJson({
  String today = '2026-11-18',
  String from = '2026-11-16',
  String to = '2026-11-22',
  List<String> dates = const ['2026-11-17', '2026-11-18'],
}) => {
  'today': today,
  'from': from,
  'to': to,
  'days': [for (final d in dates) daySummaryJson(d)],
};

Map<String, dynamic> clientMealDayJson({
  required String date,
  String today = '2026-11-18',
  List<Map<String, dynamic>> meals = const [],
  Map<String, dynamic>? totals,
  Map<String, dynamic>? target,
}) => {
  'date': date,
  'today': today,
  'planId': 'cp1',
  'planName': 'Cut 2000',
  'planStatus': 'ACTIVE',
  'dayIndex': 0,
  'notes': null,
  'editable': false,
  'meals': meals,
  'target': target,
  'totals':
      totals ??
      {
        'kcal': 1850.4,
        'proteinG': 128.0,
        'carbsG': 200.0,
        'fatG': 60.0,
        'fibreG': 25.5,
      },
};

/// Registers [handler] for the meal day of every date from 2026-11-16 to
/// 2026-11-30 under [clientId] (FakeApi matches exact paths only).
void onMealDays(FakeApi api, String clientId, FakeHandler handler) {
  for (var d = 16; d <= 30; d++) {
    api.on('GET', '/clients/$clientId/meal-days/2026-11-$d', handler);
  }
}

/// The date of the last meal day requested.
String? lastMealDayRequested(FakeApi api) {
  final days = api.requests
      .map((r) => r.uri.path)
      .where((p) => RegExp(r'meal-days/\d').hasMatch(p));
  return days.isEmpty ? null : days.last.split('/').last;
}
