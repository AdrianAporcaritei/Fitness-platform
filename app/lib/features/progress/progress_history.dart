import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';
import 'progress_labels.dart';
import 'progress_metrics.dart';

/// Measurements grouped by day, in the order given (newest first). Each row
/// lists its filled values, its author and its note; Edit / Delete when the
/// entry's `canEdit`.
class ProgressHistory extends StatelessWidget {
  const ProgressHistory({
    super.key,
    required this.items,
    required this.userId,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Measurement> items;

  /// The signed-in user, whose entries read "by you".
  final String? userId;
  final ValueChanged<Measurement> onEdit;
  final ValueChanged<Measurement> onDelete;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    final groups = <DateTime, List<Measurement>>{};
    for (final m in items) {
      final day = DateTime(
        m.measuredOn.year,
        m.measuredOn.month,
        m.measuredOn.day,
      );
      (groups[day] ??= []).add(m);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, MapEntry(key: day, value: entries))
            in groups.entries.indexed) ...[
          if (i > 0) const Divider(height: 32),
          Text(
            date.format(day),
            style: const TextStyle(
              color: AppTokens.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final m in entries)
            _HistoryRow(
              m,
              userId: userId,
              onEdit: () => onEdit(m),
              onDelete: () => onDelete(m),
            ),
        ],
      ],
    );
  }
}

enum _Action { edit, delete }

class _HistoryRow extends StatefulWidget {
  const _HistoryRow(
    this.m, {
    required this.userId,
    required this.onEdit,
    required this.onDelete,
  });

  final Measurement m;
  final String? userId;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<_HistoryRow> createState() => _HistoryRowState();
}

class _HistoryRowState extends State<_HistoryRow> {
  bool _noteExpanded = false;

  /// "72.4 kg · 18.5 % · Muscle mass 30.5 kg · Waist 80 cm": weight and body
  /// fat without a label; both muscle values as "Muscle mass", the unit tells
  /// them apart.
  String _values(AppLocalizations l, NumberFormat number) => [
    for (final metric in ProgressMetric.values)
      if (metric.valueOf(widget.m) case final v?)
        switch (metric) {
          ProgressMetric.weight ||
          ProgressMetric.bodyFat => formatValue(number, v, metric),
          ProgressMetric.musclePct || ProgressMetric.muscleMass =>
            '${l.progressHistoryMuscle} ${formatValue(number, v, metric)}',
          _ => '${metricLabel(l, metric)} ${formatValue(number, v, metric)}',
        },
  ].join(' · ');

  String _author(AppLocalizations l) {
    final author = widget.m.recordedBy;
    if (author == null) return l.progressByDeleted;
    if (author.id == widget.userId) return l.progressByYou;
    return l.progressBy(author.firstName);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final note = widget.m.notes;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_values(l, progressNumber(context))),
                const SizedBox(height: 2),
                Text(
                  _author(l),
                  style: const TextStyle(
                    color: AppTokens.textSubtle,
                    fontSize: 13,
                  ),
                ),
                if (note != null) ...[
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => setState(() => _noteExpanded = !_noteExpanded),
                    child: Text(
                      note,
                      maxLines: _noteExpanded ? null : 2,
                      overflow: _noteExpanded ? null : TextOverflow.ellipsis,
                      style: const TextStyle(color: AppTokens.textMuted),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (widget.m.canEdit)
            PopupMenuButton<_Action>(
              icon: const Icon(Icons.more_vert, size: 20),
              onSelected: (a) => switch (a) {
                _Action.edit => widget.onEdit(),
                _Action.delete => widget.onDelete(),
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: _Action.edit, child: Text(l.progressEdit)),
                PopupMenuItem(
                  value: _Action.delete,
                  child: Text(l.progressDelete),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
