import 'dart:ui';

import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/coach/dashboard/dashboard_format.dart';
import 'package:flutter_test/flutter_test.dart';

AttentionReason reason(AttentionReasonType type, {int? count, int? ofDays}) =>
    AttentionReason(type: type, count: count, ofDays: ofDays, since: null);

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ro = lookupAppLocalizations(const Locale('ro'));

  test('reasonTexts', () {
    String text(AttentionReasonType t, {int? count, int? ofDays}) =>
        reasonText(en, reason(t, count: count, ofDays: ofDays));

    expect(
      text(AttentionReasonType.missedWorkouts, count: 1),
      '1 missed workout',
    );
    expect(
      text(AttentionReasonType.missedWorkouts, count: 2),
      '2 missed workouts',
    );
    expect(
      text(AttentionReasonType.noFoodLogged, count: 3),
      'No food logged for 3+ days',
    );
    expect(
      text(AttentionReasonType.offTarget, count: 1, ofDays: 5),
      'On target 1 of 5 days',
    );
    expect(
      text(AttentionReasonType.nothingScheduled),
      'Nothing scheduled this week',
    );
    expect(text(AttentionReasonType.invitationExpired), 'Invitation expired');
  });

  test('reasonTextsRomanianPlurals', () {
    String missed(int n) =>
        reasonText(ro, reason(AttentionReasonType.missedWorkouts, count: n));

    expect(missed(1), '1 antrenament ratat');
    expect(missed(3), '3 antrenamente ratate');
    expect(missed(20), '20 de antrenamente ratate');
  });

  test('clientsTileCountsRomanianPlurals', () {
    expect(ro.dashboardClientsActive(1), '1 activ');
    expect(ro.dashboardClientsActive(3), '3 activi');
    expect(ro.dashboardClientsActive(20), '20 de activi');
    expect(ro.dashboardClientsPaused(1), '1 în pauză');
    expect(ro.dashboardClientsInvited(1), '1 invitat');
    expect(ro.dashboardClientsInvited(3), '3 invitați');
    expect(ro.dashboardClientsInvited(20), '20 de invitați');
  });

  test('clientsTileCountsEnglish', () {
    expect(en.dashboardClientsActive(1), '1 active');
    expect(en.dashboardClientsPaused(1), '1 paused');
    expect(en.dashboardClientsInvited(1), '1 invited');
  });
}
