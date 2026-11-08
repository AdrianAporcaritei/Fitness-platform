import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/notice_banner.dart';
import '../../coach/workouts/list_page_parts.dart';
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
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(errorMessage(l, e))));
      return;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    ref
      ..invalidate(clientTodayProvider)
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final result = ref.watch(clientTodayProvider);
    final today = result.value;
    final auth = ref.watch(authControllerProvider);
    final userId = auth is SignedIn ? auth.user.id : null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < listNarrowBreakpoint
            ? 16.0
            : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            if (userId != null) ...[
              ProfileEntry(clientId: userId),
              const SizedBox(height: 8),
            ],
            if (today != null)
              ..._content(l, today)
            else if (result.hasError)
              ListMessage(
                icon: Icons.error_outline,
                title: switch (result.error) {
                  final ApiError e => errorMessage(l, e),
                  _ => l.error_UNKNOWN,
                },
                action: OutlinedButton(
                  onPressed: () => ref.invalidate(clientTodayProvider),
                  child: Text(l.retry),
                ),
              )
            else
              const ListCentered(child: CircularProgressIndicator()),
          ],
        );
      },
    );
  }

  List<Widget> _content(AppLocalizations l, ClientTodayResponse t) {
    final inProgress = t.inProgress;
    final empty = inProgress == null && t.today.isEmpty && t.missed.isEmpty;
    return [
      if (!t.canAct) ...[
        NoticeBanner(l.clientNotActiveBanner),
        const SizedBox(height: 16),
      ],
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
              style: const TextStyle(color: AppTokens.textMuted),
            ),
            FilledButton(
              onPressed: () => context.go(Routes.workout(inProgress.id)),
              child: Text(l.clientContinue),
            ),
          ],
        ),
      ],
      if (t.today.isNotEmpty) ...[
        _Heading(l.clientToday),
        for (final w in t.today) _gap(_todayCard(l, w, t.canAct)),
      ],
      if (t.missed.isNotEmpty) ...[
        _Heading(l.clientMissed),
        for (final w in t.missed) _gap(_missedCard(l, w, t.canAct)),
      ],
      if (empty)
        ListMessage(
          icon: Icons.self_improvement,
          title: l.clientNothingToday,
          action: const SizedBox.shrink(),
        ),
    ];
  }

  Widget _gap(Widget card) =>
      Padding(padding: const EdgeInsets.only(bottom: 10), child: card);

  Widget _view(AppLocalizations l, ClientWorkoutSummary w) => OutlinedButton(
    onPressed: () => context.go(Routes.workout(w.id)),
    child: Text(l.clientView),
  );

  Widget _todayCard(AppLocalizations l, ClientWorkoutSummary w, bool canAct) {
    final canStart = canAct && w.status == WorkoutStatus.planned;
    return ClientWorkoutCard(
      workout: w,
      showDate: false,
      actions: [
        if (canStart)
          FilledButton(
            onPressed: _busy ? null : () => _start(w.id),
            child: Text(l.clientStart),
          )
        else
          _view(l, w),
      ],
    );
  }

  Widget _missedCard(AppLocalizations l, ClientWorkoutSummary w, bool canAct) {
    return ClientWorkoutCard(
      workout: w,
      actions: canAct
          ? [
              FilledButton(
                onPressed: _busy ? null : () => _start(w.id),
                child: Text(l.clientDoItNow),
              ),
              OutlinedButton(
                onPressed: _busy ? null : () => _skip(w.id),
                child: Text(l.clientSkip),
              ),
            ]
          : [_view(l, w)],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: AppTokens.textMuted, fontWeight: FontWeight.w600),
    ),
  );
}
