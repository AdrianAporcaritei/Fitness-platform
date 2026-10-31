import 'package:flutter/foundation.dart';

import '../../../../core/routing/router.dart';
import 'calendar_dates.dart';

final _uuid = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

enum CalendarView { week, month }

/// The date range shown, both ends inclusive.
typedef CalendarRange = ({DateTime from, DateTime to});

/// What the calendar shows. Lives in the URL
/// (`/coach/workouts/calendar?view=month&date=2026-11-04&client=<id>`).
@immutable
class CalendarQuery {
  const CalendarQuery({
    this.view = CalendarView.week,
    required this.date,
    this.clientId,
  });

  /// Missing or invalid values fall back to week / [today] / no client.
  factory CalendarQuery.fromUri(Uri uri, DateTime today) {
    final params = uri.queryParameters;
    final client = params['client'];
    return CalendarQuery(
      view: params['view'] == 'month' ? CalendarView.month : CalendarView.week,
      date: parseIsoDate(params['date'] ?? '') ?? today,
      clientId: client != null && _uuid.hasMatch(client) ? client : null,
    );
  }

  final CalendarView view;
  final DateTime date;
  final String? clientId;

  /// The URL for this query; the default view is left out, the date is not.
  Uri toUri() => Uri(
    path: Routes.coachCalendar,
    queryParameters: {
      if (view != CalendarView.week) 'view': view.name,
      'date': isoDate(date),
      'client': ?clientId,
    },
  );

  /// The same view and date for [clientId]; null shows every client.
  CalendarQuery withClient(String? clientId) =>
      CalendarQuery(view: view, date: date, clientId: clientId);

  CalendarQuery _moved(DateTime to) =>
      CalendarQuery(view: view, date: to, clientId: clientId);

  CalendarQuery previous() => _moved(switch (view) {
    CalendarView.week => addDays(date, -7),
    CalendarView.month => DateTime(date.year, date.month - 1, 1),
  });

  CalendarQuery next() => _moved(switch (view) {
    CalendarView.week => addDays(date, 7),
    CalendarView.month => DateTime(date.year, date.month + 1, 1),
  });

  CalendarRange get range {
    final days = view == CalendarView.week ? weekDays(date) : monthGrid(date);
    return (from: days.first, to: days.last);
  }

  @override
  bool operator ==(Object other) =>
      other is CalendarQuery &&
      other.view == view &&
      other.date == date &&
      other.clientId == clientId;

  @override
  int get hashCode => Object.hash(view, date, clientId);

  @override
  String toString() => 'CalendarQuery($view, $date, $clientId)';
}
