import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/tokens.dart';
import '../client_profile/section_card.dart';
import 'measurement_dialog.dart';
import 'progress_labels.dart';
import 'progress_metrics.dart';
import 'progress_repository.dart';

/// A compact summary of the client's body measurements for the profile page:
/// latest weight and change since the first, with links to the full page.
/// [canWrite] shows Add; [isOwn] sends View progress to the client's own page.
class ProgressCard extends ConsumerWidget {
  const ProgressCard({
    super.key,
    required this.clientId,
    required this.canWrite,
    required this.isOwn,
  });

  final String clientId;
  final bool canWrite;
  final bool isOwn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final key = (clientId: clientId, range: ProgressRange.all);
    return SectionCard.async<List<Measurement>>(
      title: l.progressCardTitle,
      action: canWrite
          ? TextButton.icon(
              onPressed: () =>
                  showMeasurementDialog(context, clientId: clientId),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l.progressAdd),
            )
          : null,
      value: ref.watch(measurementsProvider(key)),
      onRetry: () => ref.invalidate(measurementsProvider(key)),
      data: (items) => _Body(
        items: items,
        onView: () => context.go(
          isOwn ? Routes.progress : Routes.coachClientProgress(clientId),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.items, required this.onView});

  final List<Measurement> items;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final number = progressNumber(context);
    final date = DateFormat(
      'd MMM',
      Localizations.localeOf(context).toString(),
    );
    final weights = seriesOf(items, ProgressMetric.weight);
    final change = changeOf(weights);
    const muted = TextStyle(color: AppTokens.textMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (items.isEmpty)
          Text(l.progressEmpty, style: muted)
        else if (weights.isEmpty)
          Text(
            l.progressLastEntry(
              date.format(
                items
                    .map((m) => m.measuredOn)
                    .reduce((a, b) => a.isAfter(b) ? a : b),
              ),
            ),
            style: muted,
          )
        else ...[
          Text(
            l.progressLatestWeight(
              formatValue(number, weights.last.value, ProgressMetric.weight),
              date.format(weights.last.day),
            ),
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (change != null)
            Text(
              l.progressSinceFirst(
                formatChange(number, change, ProgressMetric.weight),
                date.format(weights.first.day),
              ),
              style: muted,
            ),
        ],
        const SizedBox(height: 8),
        TextButton(onPressed: onView, child: Text(l.progressView)),
      ],
    );
  }
}
