import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/tokens.dart';
import '../client_profile/client_profile_repository.dart';
import 'measurement_dialog.dart';
import 'progress_chart.dart';
import 'progress_history.dart';
import 'progress_labels.dart';
import 'progress_metrics.dart';
import 'progress_repository.dart';

/// Body measurements of one client: a chart of one metric over a range and
/// the history of entries. Add is shown when the caller can write.
class ProgressPage extends ConsumerStatefulWidget {
  const ProgressPage({super.key, required this.clientId});

  final String clientId;

  @override
  ConsumerState<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends ConsumerState<ProgressPage> {
  ProgressRange _range = ProgressRange.sixMonths;

  /// The metric the user chose; ignored while it has no data in the range.
  ProgressMetric? _picked;

  /// The last list loaded, kept on screen while another range loads.
  _Shown? _last;

  ({String clientId, ProgressRange range}) get _key =>
      (clientId: widget.clientId, range: _range);

  Future<void> _delete(Measurement m) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.progressDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.progressDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(progressRepositoryProvider).delete(widget.clientId, m.id);
    } catch (e) {
      final error = e is ApiError ? e : const ApiError(code: 'UNKNOWN');
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l, error))));
    }
    // Also after a failure: the entry may be gone or no longer ours.
    if (mounted) ref.invalidate(measurementsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final user = auth is SignedIn ? auth.user : null;
    final isCoach = user?.role == UserResponseRole.coach;
    final canWrite =
        ref.watch(clientSummaryProvider(widget.clientId)).value?.canWrite ??
        false;
    final measurements = ref.watch(measurementsProvider(_key));
    final loaded = measurements.value;
    if (loaded != null) {
      _last = (clientId: widget.clientId, range: _range, items: loaded);
    }
    final last = _last;
    final shown = loaded != null
        ? _last
        : measurements.isLoading && last?.clientId == widget.clientId
        ? last
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            Row(
              children: [
                if (isCoach) ...[
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () =>
                        context.go(Routes.coachClient(widget.clientId)),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    l.progressTitle,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                if (canWrite)
                  FilledButton.icon(
                    onPressed: () => showMeasurementDialog(
                      context,
                      clientId: widget.clientId,
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l.progressAdd),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _Card(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: SegmentedButton<ProgressRange>(
                    showSelectedIcon: false,
                    segments: [
                      for (final r in ProgressRange.values)
                        ButtonSegment(value: r, label: Text(rangeLabel(l, r))),
                    ],
                    selected: {_range},
                    onSelectionChanged: (s) =>
                        setState(() => _range = s.single),
                  ),
                ),
                const SizedBox(height: 16),
                ...switch (measurements) {
                  _ when shown != null => [
                    if (loaded == null) ...[
                      const LinearProgressIndicator(minHeight: 2),
                      const SizedBox(height: 14),
                    ],
                    if (shown.items.isEmpty)
                      Text(
                        shown.range == ProgressRange.all
                            ? l.progressEmpty
                            : l.progressEmptyRange,
                        style: const TextStyle(color: AppTokens.textMuted),
                      )
                    else
                      ..._chart(l, shown.items, shown.range),
                  ],
                  AsyncValue(:final error?) => [
                    _LoadError(
                      error: error is ApiError
                          ? error
                          : const ApiError(code: 'UNKNOWN'),
                      onRetry: () => ref.invalidate(measurementsProvider(_key)),
                    ),
                  ],
                  _ => [
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
                },
              ],
            ),
            if (shown?.items case final items? when items.isNotEmpty) ...[
              const SizedBox(height: 16),
              _Card(
                children: [
                  ProgressHistory(
                    items: items,
                    userId: user?.id,
                    onEdit: (m) => showMeasurementDialog(
                      context,
                      clientId: widget.clientId,
                      existing: m,
                    ),
                    onDelete: _delete,
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  /// Metric chips, summary and chart for a non-empty list.
  List<Widget> _chart(
    AppLocalizations l,
    List<Measurement> items,
    ProgressRange range,
  ) {
    final withData = {
      for (final m in ProgressMetric.values)
        if (items.any((i) => m.valueOf(i) != null)) m,
    };
    final picked = _picked;
    final metric = picked != null && withData.contains(picked)
        ? picked
        : withData.contains(ProgressMetric.weight)
        ? ProgressMetric.weight
        : ProgressMetric.values.firstWhere(
            withData.contains,
            orElse: () => ProgressMetric.weight,
          );
    final points = seriesOf(items, metric);
    final change = changeOf(points);
    final number = progressNumber(context);
    return [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final m in ProgressMetric.values)
            ChoiceChip(
              label: Text(metricLabel(l, m)),
              selected: m == metric,
              onSelected: withData.contains(m)
                  ? (_) => setState(() => _picked = m)
                  : null,
            ),
        ],
      ),
      const SizedBox(height: 16),
      if (points.isNotEmpty)
        Text(
          formatValue(number, points.last.value, metric),
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      if (change != null)
        Text(
          l.progressChangeInRange(
            formatChange(number, change, metric),
            rangeWords(l, range),
          ),
          style: const TextStyle(color: AppTokens.textMuted),
        ),
      const SizedBox(height: 16),
      if (points.length < 2)
        Text(
          l.progressNeedTwo,
          style: const TextStyle(color: AppTokens.textMuted),
        )
      else
        SizedBox(
          height: 240,
          child: ProgressChart(points: points, metric: metric),
        ),
    ];
  }
}

typedef _Shown = ({
  String clientId,
  ProgressRange range,
  List<Measurement> items,
});

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTokens.surface,
        border: Border.all(color: AppTokens.border),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});

  final ApiError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          errorMessage(l, error),
          style: const TextStyle(color: AppTokens.errorText),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: onRetry, child: Text(l.retry)),
      ],
    );
  }
}
