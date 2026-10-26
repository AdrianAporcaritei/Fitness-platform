import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/web/leave_warning.dart';
import '../../../../core/widgets/confirm_dialog.dart';

/// Whether the workout editor holds changes that are not saved. The editor
/// keeps it up to date; the editor routes ask before leaving while it is true.
class UnsavedChanges extends Notifier<bool> {
  @override
  bool build() => false;

  /// Sets the flag and the browser's leave warning to [value].
  void set(bool value) {
    if (!ref.mounted) return;
    state = value;
    setLeaveWarning(value);
  }
}

final unsavedChangesProvider = NotifierProvider<UnsavedChanges, bool>(
  UnsavedChanges.new,
);

/// The editor routes' `onExit`: with unsaved changes asks "Discard changes?"
/// and returns the answer; otherwise `true` (leave).
Future<bool> confirmLeave(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  if (!container.read(unsavedChangesProvider)) return true;
  final l = AppLocalizations.of(context);
  final discard = await showConfirmDialog(
    context,
    title: l.workoutDiscardTitle,
    body: l.workoutDiscardBody,
    confirmLabel: l.workoutDiscard,
    cancelLabel: l.workoutKeepEditing,
    destructive: true,
  );
  if (discard) container.read(unsavedChangesProvider.notifier).set(false);
  return discard;
}
