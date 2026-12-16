import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/app_snack.dart';
import '../../core/ui/status_badge.dart';
import '../client_profile/server_errors.dart';
import '../coach/workouts/calendar/calendar_dates.dart';
import 'nutrition_feedback_repository.dart';

const maxNutritionFeedbackLength = 2000;

/// The coaches' feedback on what the client ate on [date], under the day's
/// totals. The coach ([asCoach]) gives, edits or deletes their own while the
/// day allows it (`canWrite`); everything else is read-only. Renders nothing
/// (not even spacing) while loading, and when there is no feedback and none
/// can be given. A coach sees a load failure with Retry.
class NutritionFeedbackCard extends ConsumerWidget {
  const NutritionFeedbackCard({
    super.key,
    required this.clientId,
    required this.date,
    required this.asCoach,
  });

  final String clientId;
  final DateTime date;
  final bool asCoach;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final key = (clientId: clientId, date: dateOnly(date));
    final value = ref.watch(nutritionFeedbackProvider(key));
    final data = value.value;
    final Widget body;
    if (data == null) {
      final error = value.error;
      if (!asCoach || error == null) return const SizedBox.shrink();
      body = _LoadError(
        error: error,
        onRetry: () => ref.invalidate(nutritionFeedbackProvider(key)),
      );
    } else {
      final canWrite = asCoach && data.canWrite;
      if (data.items.isEmpty && !canWrite) return const SizedBox.shrink();
      body = _FeedbackBody(
        // A new day starts from a fresh form.
        key: ValueKey(key.date),
        clientId: clientId,
        date: key.date,
        asCoach: asCoach,
        data: data,
        canWrite: canWrite,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.nutritionFeedbackTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            body,
          ],
        ),
      ),
    );
  }
}

String verdictLabel(AppLocalizations l, NutritionVerdict v) => switch (v) {
  NutritionVerdict.onTrack => l.nutritionVerdictOnTrack,
  NutritionVerdict.partly => l.nutritionVerdictPartly,
  NutritionVerdict.offTrack => l.nutritionVerdictOffTrack,
  NutritionVerdict.$unknown => '',
};

StatusKind verdictKind(NutritionVerdict v) => switch (v) {
  NutritionVerdict.onTrack => StatusKind.success,
  NutritionVerdict.partly => StatusKind.warning,
  NutritionVerdict.offTrack => StatusKind.error,
  NutritionVerdict.$unknown => StatusKind.neutral,
};

class _FeedbackBody extends ConsumerStatefulWidget {
  const _FeedbackBody({
    super.key,
    required this.clientId,
    required this.date,
    required this.asCoach,
    required this.data,
    required this.canWrite,
  });

  final String clientId;
  final DateTime date;
  final bool asCoach;
  final NutritionDayReviews data;

  /// The coach may give feedback on this day.
  final bool canWrite;

  @override
  ConsumerState<_FeedbackBody> createState() => _FeedbackBodyState();
}

class _FeedbackBodyState extends ConsumerState<_FeedbackBody> {
  final _server = ServerErrors();
  final _note = TextEditingController();
  NutritionVerdict? _verdict;

  /// The coach reopened their own feedback in the form.
  bool _editing = false;
  bool _busy = false;

  ({String clientId, DateTime date}) get _key =>
      (clientId: widget.clientId, date: widget.date);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// The signed-in coach's own feedback that they can still change.
  NutritionDayReview? get _mine =>
      widget.data.items.where((r) => r.canEdit).firstOrNull;

  /// Reloads the day and waits for it, so the card never shows the old
  /// answer once the busy state ends. A failed reload shows in the card.
  Future<void> _reload() async {
    ref.invalidate(nutritionFeedbackProvider(_key));
    try {
      await ref.read(nutritionFeedbackProvider(_key).future);
    } catch (_) {}
  }

  void _edit(NutritionDayReview mine) => setState(() {
    _server.clear();
    _editing = true;
    _verdict = mine.verdict;
    _note.text = mine.message ?? '';
  });

  void _cancelEdit() => setState(() {
    _server.clear();
    _editing = false;
    _verdict = null;
    _note.clear();
  });

  Future<void> _save() async {
    final verdict = _verdict;
    if (_busy || verdict == null) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final note = _note.text.trim();
    setState(() {
      _server.clear();
      _busy = true;
    });
    try {
      await ref
          .read(nutritionFeedbackRepositoryProvider)
          .set(
            widget.clientId,
            widget.date,
            SetNutritionDayReviewRequest(
              verdict: verdict,
              message: note.isEmpty ? null : note,
            ),
          );
      if (!mounted) return;
      await _reload();
      if (!mounted) return;
      setState(() {
        _editing = false;
        _verdict = null;
        _note.clear();
      });
    } catch (e) {
      if (!mounted) return;
      final error = e is ApiError ? e : const ApiError(code: 'UNKNOWN');
      if (error.fieldErrors.any((f) => f.field == 'message')) {
        setState(() => _server.set(l, error, const {'message'}));
      } else {
        // Like the diary's own writes: a snackbar, and the day reloaded in
        // case it changed under us (relationship, day rules).
        showAppSnackOn(
          messenger,
          detailedErrorMessage(l, error),
          kind: SnackKind.error,
        );
        ref.invalidate(nutritionFeedbackProvider(_key));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.nutritionFeedbackDeleteTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.reviewsDeleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(nutritionFeedbackRepositoryProvider)
          .delete(widget.clientId, widget.date);
    } catch (e) {
      showAppSnackOn(
        messenger,
        detailedErrorMessage(l, e),
        kind: SnackKind.error,
      );
    }
    // Also after a failure: the feedback may be gone or no longer ours.
    if (!mounted) return;
    await _reload();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final myId = auth is SignedIn ? auth.user.id : null;
    final mine = _mine;
    final showForm = widget.canWrite && (mine == null || _editing);
    final shown = [
      for (final r in widget.data.items)
        if (!(_editing && identical(r, mine))) r,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in shown)
          _FeedbackTile(
            review: r,
            showCoach: !widget.asCoach || !(r.canEdit || r.coach.id == myId),
            onEdit: r.canEdit && widget.canWrite && !_busy
                ? () => _edit(r)
                : null,
            onDelete: r.canEdit && !_busy ? _delete : null,
          ),
        if (showForm) ...[
          if (shown.isNotEmpty) const SizedBox(height: 8),
          ..._form(context),
        ],
      ],
    );
  }

  List<Widget> _form(BuildContext context) {
    final l = AppLocalizations.of(context);
    return [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final v in NutritionVerdict.$valuesDefined)
            ChoiceChip(
              label: Text(verdictLabel(l, v)),
              selected: _verdict == v,
              onSelected: _busy
                  ? null
                  : (on) => setState(() => _verdict = on ? v : null),
            ),
        ],
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _note,
        enabled: !_busy,
        maxLength: maxNutritionFeedbackLength,
        minLines: 2,
        maxLines: 6,
        onChanged: (_) => setState(() => _server.clearField('message')),
        decoration: InputDecoration(
          hintText: l.nutritionFeedbackNoteHint,
          errorText: _server.field(l, 'message'),
          errorMaxLines: 3,
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        alignment: WrapAlignment.end,
        spacing: 8,
        runSpacing: 8,
        children: [
          if (_editing)
            TextButton(
              onPressed: _busy ? null : _cancelEdit,
              style: TextButton.styleFrom(foregroundColor: AppTokens.textMuted),
              child: Text(l.cancel),
            ),
          FilledButton(
            onPressed: _verdict != null && !_busy ? _save : null,
            child: _busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l.nutritionFeedbackSave),
          ),
        ],
      ),
    ];
  }
}

enum _FeedbackAction { edit, delete }

/// One coach's feedback: verdict badge, optionally "By {coach}", the note,
/// and a menu when [onEdit] / [onDelete] are given.
class _FeedbackTile extends StatelessWidget {
  const _FeedbackTile({
    required this.review,
    required this.showCoach,
    this.onEdit,
    this.onDelete,
  });

  final NutritionDayReview review;
  final bool showCoach;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final message = review.message;
    final coach = '${review.coach.firstName} ${review.coach.lastName}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge(
                  verdictKind(review.verdict),
                  verdictLabel(l, review.verdict),
                ),
                if (showCoach) ...[
                  const SizedBox(height: 4),
                  Text(l.reviewsByCoach(coach), style: text.bodySmall!.muted),
                ],
                if (message != null) ...[
                  const SizedBox(height: 6),
                  Text(message, style: text.bodyMedium),
                ],
              ],
            ),
          ),
          if (onEdit != null || onDelete != null)
            PopupMenuButton<_FeedbackAction>(
              icon: const Icon(Icons.more_vert, color: AppTokens.textMuted),
              onSelected: (a) => switch (a) {
                _FeedbackAction.edit => onEdit?.call(),
                _FeedbackAction.delete => onDelete?.call(),
              },
              itemBuilder: (_) => [
                if (onEdit != null)
                  PopupMenuItem(
                    value: _FeedbackAction.edit,
                    child: Text(l.nutritionFeedbackEdit),
                  ),
                if (onDelete != null)
                  PopupMenuItem(
                    value: _FeedbackAction.delete,
                    child: Text(
                      l.reviewsDeleteAction,
                      style: const TextStyle(color: AppTokens.errorText),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          detailedErrorMessage(l, error),
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(color: AppTokens.errorText),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: onRetry, child: Text(l.retry)),
      ],
    );
  }
}
