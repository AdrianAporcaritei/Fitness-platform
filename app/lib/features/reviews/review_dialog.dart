import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/form_error_banner.dart';
import '../client_profile/server_errors.dart';
import 'review_format.dart';
import 'review_widgets.dart';
import 'reviews_repository.dart';

const maxReviewMessageLength = 2000;

/// How many started weeks the week picker offers, the current one included.
const reviewPickerWeeks = 12;

/// Write a weekly review, or edit [editing]. True when it was saved; the
/// review providers are then reloaded.
Future<bool> showReviewDialog(
  BuildContext context, {
  required String clientId,
  WeeklyReview? editing,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => ReviewDialog(clientId: clientId, editing: editing),
  );
  return saved ?? false;
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// The Mondays the picker offers, newest first: [reviewPickerWeeks] weeks
/// back from the current one, none before the relationship's first week.
List<DateTime> pickerWeeks(WeeklyReviewPage page) {
  final current = _day(page.currentWeekStart);
  final first = page.firstWeekStart == null ? null : _day(page.firstWeekStart!);
  return [
    for (var i = 0; i < reviewPickerWeeks; i++)
      DateTime(current.year, current.month, current.day - 7 * i),
  ].where((w) => first == null || !w.isBefore(first)).toList();
}

/// Last week if [mine] has no review of it, else the newest week of [weeks]
/// without one, else the current week.
DateTime defaultWeek(
  WeeklyReviewPage page,
  List<DateTime> weeks,
  Map<DateTime, WeeklyReview> mine,
) {
  final current = _day(page.currentWeekStart);
  final last = DateTime(current.year, current.month, current.day - 7);
  if (weeks.contains(last) && !mine.containsKey(last)) return last;
  return weeks.where((w) => !mine.containsKey(w)).firstOrNull ?? current;
}

class ReviewDialog extends ConsumerStatefulWidget {
  const ReviewDialog({super.key, required this.clientId, this.editing});

  final String clientId;
  final WeeklyReview? editing;

  @override
  ConsumerState<ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends ConsumerState<ReviewDialog> {
  final _server = ServerErrors();
  late final _message = TextEditingController(
    text: widget.editing?.message ?? '',
  );
  late int _rating = widget.editing?.rating ?? 0;

  /// Null until the week bounds load (unless editing).
  late DateTime? _week = widget.editing == null
      ? null
      : _day(widget.editing!.weekStart);

  /// The review being edited; null while writing a new one.
  late String? _editingId = widget.editing?.id;

  /// What was typed for weeks without a review of mine, kept while the
  /// coach looks at other weeks.
  final _drafts = <DateTime, ({int rating, String message})>{};

  /// A save hit the coach's existing review of the week (409).
  bool _conflict = false;
  bool _submitting = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  bool get _valid => _rating > 0 && _message.text.trim().isNotEmpty;

  /// The signed-in coach's reviews (those they can edit) by week.
  static Map<DateTime, WeeklyReview> _mine(WeeklyReviewPage page) => {
    for (final r in page.items)
      if (r.canEdit) _day(r.weekStart): r,
  };

  void _pickWeek(DateTime week, Map<DateTime, WeeklyReview> mine) {
    setState(() {
      _server.clear();
      _conflict = false;
      // Keep what was typed for a week without a review of mine.
      final from = _week;
      if (from != null && _editingId == null) {
        _drafts[from] = (rating: _rating, message: _message.text);
      }
      _week = week;
      final existing = mine[week];
      if (existing != null) {
        _editingId = existing.id;
        _rating = existing.rating;
        _message.text = existing.message;
      } else {
        final draft = _drafts[week];
        _editingId = null;
        _rating = draft?.rating ?? 0;
        _message.text = draft?.message ?? '';
      }
    });
  }

  Future<void> _submit() async {
    final week = _week;
    if (_submitting || !_valid || week == null) return;
    setState(() {
      _server.clear();
      _submitting = true;
    });
    final l = AppLocalizations.of(context);
    final message = _message.text.trim();
    final repo = ref.read(reviewsRepositoryProvider);
    try {
      final id = _editingId;
      if (id == null) {
        await repo.create(
          widget.clientId,
          CreateWeeklyReviewRequest(
            weekStart: week,
            rating: _rating,
            message: message,
          ),
        );
      } else {
        await repo.update(
          widget.clientId,
          id,
          UpdateWeeklyReviewRequest(rating: _rating, message: message),
        );
      }
      if (!mounted) return;
      invalidateReviews(ref, widget.clientId);
      Navigator.of(context).pop(true);
    } on ApiError catch (e) {
      if (!mounted) return;
      final existingId = e.existingId;
      if (e.code == 'WEEKLY_REVIEW_EXISTS' && existingId != null) {
        // Keep what was typed; the next save updates that review.
        setState(() {
          _editingId = existingId;
          _conflict = true;
        });
        invalidateReviews(ref, widget.clientId);
      } else {
        setState(() => _server.set(l, e, const {'message'}));
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _server.set(l, const ApiError(code: 'UNKNOWN'), const {}),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final recent = ref.watch(recentReviewsProvider(widget.clientId));
    final page = recent.value;
    // Built first: the first build picks the default week, which may switch
    // the dialog to editing.
    final form = page == null ? null : _form(l, page);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _editingId == null ? l.reviewsNewTitle : l.reviewsEditTitle,
                style: text.titleLarge,
              ),
              const SizedBox(height: 20),
              if (form != null)
                ...form
              else if (recent.error case final error?) ...[
                FormErrorBanner(
                  errorMessage(
                    l,
                    error is ApiError ? error : const ApiError(code: 'UNKNOWN'),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton(
                    onPressed: () =>
                        ref.invalidate(recentReviewsProvider(widget.clientId)),
                    child: Text(l.retry),
                  ),
                ),
              ] else
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(false),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTokens.textMuted,
                    ),
                    child: Text(l.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: page != null && _valid && !_submitting
                        ? _submit
                        : null,
                    child: _submitting
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l.save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _form(AppLocalizations l, WeeklyReviewPage page) {
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final mine = _mine(page);
    // The week of an existing review cannot change, so the field only shows
    // it (it may be older than the picker's range).
    final locked = widget.editing != null;
    final weeks = locked ? [_week!] : pickerWeeks(page);
    final week = _week ??= _initialWeek(page, weeks, mine);
    final banner = _server.banner;
    return [
      if (_conflict) ...[
        _Notice(l.reviewsExistsNotice),
        const SizedBox(height: 16),
      ],
      if (banner != null) ...[
        FormErrorBanner(banner),
        const SizedBox(height: 16),
      ],
      DropdownButtonFormField<DateTime>(
        initialValue: week,
        // A new key per week keeps the field in step when the week changes
        // from code (initialValue is read once).
        key: ValueKey(week),
        isExpanded: true,
        decoration: InputDecoration(labelText: l.reviewsWeek),
        onChanged: locked || _submitting
            ? null
            : (w) {
                if (w != null && w != _week) _pickWeek(w, mine);
              },
        items: [
          for (final w in weeks)
            DropdownMenuItem(
              value: w,
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      weekLabel(w, locale),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (mine.containsKey(w)) ...[
                    const SizedBox(width: 8),
                    Text(l.reviewsReviewed, style: text.bodySmall!.muted),
                  ],
                ],
              ),
            ),
        ],
      ),
      const SizedBox(height: 20),
      Text(l.reviewsRating, style: text.titleSmall!.muted),
      const SizedBox(height: 4),
      Align(
        alignment: Alignment.centerLeft,
        child: StarPicker(
          value: _rating,
          onChanged: (v) => setState(() {
            _rating = v;
            _server.clear();
          }),
        ),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _message,
        maxLength: maxReviewMessageLength,
        minLines: 3,
        maxLines: 8,
        onChanged: (_) => setState(() => _server.clearField('message')),
        decoration: InputDecoration(
          labelText: l.reviewsMessage,
          alignLabelWithHint: true,
          errorText: _server.field(l, 'message'),
          errorMaxLines: 3,
        ),
      ),
    ];
  }

  /// The default week; loads the coach's review when it is one of theirs.
  DateTime _initialWeek(
    WeeklyReviewPage page,
    List<DateTime> weeks,
    Map<DateTime, WeeklyReview> mine,
  ) {
    final week = defaultWeek(page, weeks, mine);
    final existing = mine[week];
    if (existing != null) {
      _editingId = existing.id;
      _rating = existing.rating;
      _message.text = existing.message;
    }
    return week;
  }
}

/// An informational line above the form.
class _Notice extends StatelessWidget {
  const _Notice(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTokens.infoSurface,
        border: Border.all(color: AppTokens.infoBorder),
        borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: AppTokens.info, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium!
                    .copyWith(color: AppTokens.info),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
