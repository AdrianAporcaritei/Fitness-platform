import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/web/leave_warning.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import 'workout_draft.dart';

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

/// For an editor page whose state reports unsaved changes to
/// [unsavedChangesProvider]: it supplies [hasUnsavedChanges] and calls
/// [reportUnsavedChanges] from `build`; leaving the page clears the flag.
mixin UnsavedChangesReporter<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  /// Kept from [initState]: `ref` cannot be used in [dispose].
  late final UnsavedChanges unsavedNotifier;

  /// The edited content differs from what was loaded or saved.
  bool get hasUnsavedChanges;

  @override
  void initState() {
    super.initState();
    unsavedNotifier = ref.read(unsavedChangesProvider.notifier);
  }

  @override
  void dispose() {
    // A provider cannot change while the tree is being finalized: drop the
    // browser warning now and clear the flag right after.
    setLeaveWarning(false);
    final unsaved = unsavedNotifier;
    Future.microtask(() => unsaved.set(false));
    super.dispose();
  }

  /// Reports [hasUnsavedChanges] to [unsavedChangesProvider] (and so to the
  /// leave guard) after this frame; a provider cannot change during build.
  void reportUnsavedChanges() {
    if (hasUnsavedChanges == ref.read(unsavedChangesProvider)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && hasUnsavedChanges != ref.read(unsavedChangesProvider)) {
        unsavedNotifier.set(hasUnsavedChanges);
      }
    });
  }
}

/// Edits typed while a new workout was being created. The new and the saved
/// workout are different routes, so their editors cannot share state: the
/// first leaves the edits here and the second picks them up.
class CarriedEdit {
  ({String id, WorkoutDraft draft, WorkoutDraft loaded})? _edit;

  void put(String id, WorkoutDraft draft, WorkoutDraft loaded) =>
      _edit = (id: id, draft: draft, loaded: loaded);

  /// The edit left for workout [id], once; anything else is dropped.
  ({WorkoutDraft draft, WorkoutDraft loaded})? take(String? id) {
    final edit = _edit;
    _edit = null;
    if (edit == null || edit.id != id) return null;
    return (draft: edit.draft, loaded: edit.loaded);
  }
}

final carriedEditProvider = Provider<CarriedEdit>((ref) => CarriedEdit());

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
