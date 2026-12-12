import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/l10n/app_localizations.dart';

/// The line shown for one reason a client or invitation needs attention.
String reasonText(AppLocalizations l, AttentionReason r) => switch (r.type) {
  AttentionReasonType.missedWorkouts => l.dashboardReasonMissed(r.count ?? 0),
  AttentionReasonType.noFoodLogged => l.dashboardReasonNoFood(r.count ?? 0),
  AttentionReasonType.offTarget => l.dashboardReasonOffTarget(
    r.count ?? 0,
    r.ofDays ?? 0,
  ),
  AttentionReasonType.nothingScheduled => l.dashboardReasonNothingScheduled,
  AttentionReasonType.invitationExpired => l.dashboardReasonInvitationExpired,
  AttentionReasonType.$unknown => '',
};
