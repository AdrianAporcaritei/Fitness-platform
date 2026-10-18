import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';
import 'client_profile_repository.dart';
import 'health_note_form_dialog.dart';
import 'profile_labels.dart';
import 'section_card.dart';
import 'status_change.dart';

/// The client's health notes, in the order the server returns them (active
/// first). [canWrite] shows the Add button; each note's own flags decide its
/// Edit and Mark inactive buttons.
class HealthNotesSection extends ConsumerStatefulWidget {
  const HealthNotesSection({
    super.key,
    required this.clientId,
    required this.canWrite,
  });

  final String clientId;
  final bool canWrite;

  @override
  ConsumerState<HealthNotesSection> createState() => _HealthNotesSectionState();
}

class _HealthNotesSectionState extends ConsumerState<HealthNotesSection> {
  final _busy = <String>{};

  void _reload() => ref.invalidate(healthNotesProvider(widget.clientId));

  /// For callbacks that may run after the page was left.
  void _reloadIfMounted() {
    if (mounted) _reload();
  }

  /// Reloads whether or not the dialog saved: a failed save (deleted or
  /// someone else's note) means the list on screen is stale.
  Future<void> _open(HealthNote? initial) async {
    await HealthNoteFormDialog.show(
      context,
      clientId: widget.clientId,
      initial: initial,
    );
    _reloadIfMounted();
  }

  Future<void> _setActive(HealthNote note, bool active) async {
    setState(() => _busy.add(note.id));
    await runStatusChange(
      context,
      change: () => ref
          .read(clientProfileRepositoryProvider)
          .setHealthNoteActive(widget.clientId, note.id, active),
      reload: _reloadIfMounted,
    );
    if (mounted) setState(() => _busy.remove(note.id));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SectionCard.async<List<HealthNote>>(
      title: l.healthNotesSectionTitle,
      action: widget.canWrite
          ? TextButton(
              onPressed: () => _open(null),
              child: Text(l.addHealthNote),
            )
          : null,
      value: ref.watch(healthNotesProvider(widget.clientId)),
      onRetry: _reload,
      data: (notes) => notes.isEmpty
          ? Text(
              l.healthNotesEmpty,
              style: const TextStyle(color: AppTokens.textMuted),
            )
          : Column(
              children: [
                for (final (i, note) in notes.indexed) ...[
                  if (i > 0) const Divider(height: 24),
                  _NoteTile(
                    note,
                    busy: _busy.contains(note.id),
                    onEdit: () => _open(note),
                    onSetActive: (active) => _setActive(note, active),
                  ),
                ],
              ],
            ),
    );
  }
}

class _NoteTile extends StatelessWidget {
  const _NoteTile(
    this.note, {
    required this.busy,
    required this.onEdit,
    required this.onSetActive,
  });

  final HealthNote note;
  final bool busy;
  final VoidCallback onEdit;
  final ValueChanged<bool> onSetActive;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final since = note.sinceDate;
    final muted = note.active ? null : AppTokens.textMuted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              healthNoteTypeLabel(l, note.type),
              style: TextStyle(fontWeight: FontWeight.w600, color: muted),
            ),
            if (!note.active)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppTokens.surface3,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  child: Text(
                    l.healthNoteInactive,
                    style: const TextStyle(
                      color: AppTokens.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(note.description, style: TextStyle(color: muted)),
        const SizedBox(height: 4),
        Wrap(
          spacing: 12,
          children: [
            Text(
              authorLabel(l, note.createdBy),
              style: const TextStyle(color: AppTokens.textSubtle, fontSize: 13),
            ),
            if (since != null)
              Text(
                l.healthNoteSince(DateFormat.yMMMd(locale).format(since)),
                style: const TextStyle(
                  color: AppTokens.textSubtle,
                  fontSize: 13,
                ),
              ),
          ],
        ),
        if (note.canEdit || note.canChangeStatus)
          Wrap(
            spacing: 8,
            children: [
              if (note.canEdit)
                TextButton(
                  onPressed: busy ? null : onEdit,
                  child: Text(l.edit),
                ),
              if (note.canChangeStatus)
                TextButton(
                  onPressed: busy ? null : () => onSetActive(!note.active),
                  child: Text(
                    note.active
                        ? l.healthNoteDeactivate
                        : l.healthNoteReactivate,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
