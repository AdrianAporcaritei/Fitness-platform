import 'dart:convert';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

/// A diary day wrapping the meal day [mealDay] (its date, today, totals as
/// planned and target).
Map<String, dynamic> diaryOfMealDay(
  Map<String, dynamic> mealDay, {
  bool loggable = false,
  List<Map<String, dynamic>> extras = const [],
  String? notes,
  Map<String, dynamic>? eaten,
}) => diaryDayJson(
  date: mealDay['date'] as String,
  today: mealDay['today'] as String,
  loggable: loggable,
  mealDay: mealDay,
  extras: extras,
  notes: notes,
  eaten: eaten,
  planned: (mealDay['totals'] as Map).cast<String, dynamic>(),
  target: (mealDay['target'] as Map?)?.cast<String, dynamic>(),
);

/// Turns a meal-day handler into a diary-day handler: a meal day becomes the
/// diary's `mealDay`, MEAL_DAY_NOT_FOUND a diary day without a plan, other
/// answers pass through.
FakeHandler diaryFromMealDays(
  FakeHandler mealDays, {
  bool loggable = false,
  String today = '2026-11-18',
}) => (r) async {
  final res = await mealDays(r);
  final body = res.body.isEmpty ? null : jsonDecode(res.body);
  if (res.status == 200 && body is Map && body.containsKey('meals')) {
    return FakeResponse.json(
      200,
      diaryOfMealDay(body.cast<String, dynamic>(), loggable: loggable),
    );
  }
  if (body is Map && body['code'] == 'MEAL_DAY_NOT_FOUND') {
    return FakeResponse.json(
      200,
      diaryDayJson(
        date: r.uri.path.split('/').last,
        today: today,
        loggable: loggable,
      ),
    );
  }
  return res;
};

/// Registers [handler] for the diary day of every date from 2026-11-16 to
/// 2026-11-30 under [clientId] (FakeApi matches exact paths only).
void onDiaryDays(FakeApi api, String clientId, FakeHandler handler) {
  for (var d = 16; d <= 30; d++) {
    api.on('GET', '/clients/$clientId/diary/2026-11-$d', handler);
  }
}

/// The date of the last diary day requested.
String? lastDiaryDayRequested(FakeApi api) {
  final days = api.requests
      .map((r) => r.uri.path)
      .where((p) => RegExp(r'/diary/\d{4}-\d{2}-\d{2}$').hasMatch(p));
  return days.isEmpty ? null : days.last.split('/').last;
}
