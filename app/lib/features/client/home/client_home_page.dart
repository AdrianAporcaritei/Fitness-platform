import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/app_snack.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/notice_banner.dart';
import '../../coach/workouts/list_page_parts.dart';
import '../../overview/overview_repository.dart';
import '../../overview/overview_view.dart';
import '../../reviews/weekly_reviews_card.dart';
import '../../tasks/tasks_card.dart';
import '../../../core/auth/auth_controller.dart';
import '../client_workouts_repository.dart';
import 'profile_entry.dart';
import '../workouts/client_workout_card.dart';
import '../workouts/skip_dialog.dart';

/// The client's home: the workout in progress, today's workouts and the
/// missed ones, with Start / Do it now / Skip while the coaching is active.
class ClientHomePage extends ConsumerStatefulWidget {
  const ClientHomePage({super.key});

  @override
  ConsumerState<ClientHomePage> createState() => _ClientHomePageState();
}

class _ClientHomePageState extends ConsumerState<ClientHomePage> {
  bool _busy = false;

  Future<void> _start(String id) async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(clientWorkoutsRepositoryProvider).start(id);
    } on ApiError catch (e) {
      showAppSnackOn(messenger, errorMessage(l, e), kind: SnackKind.error);
      return;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    ref
      ..invalidate(clientTodayProvider)
      ..invalidate(overviewProvider)
      ..invalidate(clientUpcomingProvider)
      ..invalidate(clientWorkoutProvider(id));
    router.go(Routes.workout(id));
  }

  Future<void> _skip(String id) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await showSkipDialog(context, ref, id);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The overview's buttons under each workout card: Start / View today,
  /// Do it now / Skip for the missed, nothing on other days or when the
  /// coaching is not active.
  List<Widget> _actions(
    AppLocalizations l,
    ClientWorkoutSummary w, {
    required bool isToday,
    required bool isMissed,
    required bool canAct,
  }) {
    if (!canAct) return const [];
    if (isMissed) {
      return [
        FilledButton(
          onPressed: _busy ? null : () => _start(w.id),
          child: Text(l.clientDoItNow),
        ),
        OutlinedButton(
          onPressed: _busy ? null : () => _skip(w.id),
          child: Text(l.clientSkip),
        ),
      ];
    }
    if (!isToday) return const [];
    return [
      if (w.status == WorkoutStatus.planned)
        FilledButton(
          onPressed: _busy ? null : () => _start(w.id),
          child: Text(l.clientStart),
        )
      else if (w.status == WorkoutStatus.inProgress)
        FilledButton(
          onPressed: () => context.go(Routes.workout(w.id)),
          child: Text(l.clientContinue),
        )
      else
        OutlinedButton(
          onPressed: () => context.go(Routes.workout(w.id)),
          child: Text(l.clientView),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final userId = auth is SignedIn ? auth.user.id : null;
    // The same key OverviewView loads first, so this adds no request.
    final first = userId == null
        ? null
        : ref.watch(overviewProvider((clientId: userId, date: null))).value;
    final inProgress = first?.inProgress;
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < listNarrowBreakpoint
            ? 16.0
            : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            if (inProgress != null) ...[
              _Heading(l.clientHomeInProgress),
              ClientWorkoutCard(
                workout: inProgress,
                actions: [
                  Text(
                    l.clientSetsProgress(
                      inProgress.doneSetCount,
                      inProgress.setCount,
                    ),
                    style: Theme.of(context).textTheme.bodyMedium!.muted,
                  ),
                  FilledButton(
                    onPressed: () => context.go(Routes.workout(inProgress.id)),
                    child: Text(l.clientContinue),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            if (first != null && !first.canAct) ...[
              NoticeBanner(l.clientNotActiveBanner),
              const SizedBox(height: 16),
            ],
            if (userId != null) ...[
              ProfileEntry(clientId: userId),
              const SizedBox(height: 8),
              OverviewView(
                clientId: userId,
                isCoach: false,
                actions:
                    (
                      w, {
                      required isToday,
                      required isMissed,
                      required canAct,
                    }) => _actions(
                      l,
                      w,
                      isToday: isToday,
                      isMissed: isMissed,
                      canAct: canAct,
                    ),
              ),
              WeeklyReviewsCard(
                clientId: userId,
                isCoach: false,
                canWrite: false,
              ),
              TasksCard(clientId: userId, isCoach: false),
            ],
          ],
        );
      },
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall?.muted),
  );
}
