import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ana_fit_lab/core/theme/text_styles.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/router.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/form_error_banner.dart';
import '../workouts_tabs.dart';
import 'exercise_labels.dart';
import 'exercises_repository.dart';

const _maxName = 120;
const _maxInstructions = 5000;

/// Create ([id] null) or edit one of the coach's own exercises.
class ExerciseFormPage extends ConsumerWidget {
  const ExerciseFormPage({super.key, this.id});

  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final id = this.id;
    final Widget content;
    if (id == null) {
      content = const _ExerciseForm();
    } else {
      final result = ref.watch(exerciseProvider(id));
      final exercise = result.value;
      if (result.hasError && !result.isLoading) {
        final error = result.error;
        final notFound =
            error is ApiError && error.code == 'EXERCISE_NOT_FOUND';
        content = _Message(
          notFound
              ? l.exerciseNotFound
              : errorMessage(
                  l,
                  error is ApiError ? error : const ApiError(code: 'UNKNOWN'),
                ),
          onRetry: notFound ? null : () => ref.invalidate(exerciseProvider(id)),
        );
      } else if (exercise == null) {
        content = const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        );
      } else if (exercise.scope != ExerciseScope.mine || exercise.deleted) {
        content = _Message(l.exerciseNotFound);
      } else {
        content = _ExerciseForm(initial: exercise);
      }
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            WorkoutsTabs(location: Routes.coachExercises),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => context.go(
                  id == null ? Routes.coachExercises : Routes.coachExercise(id),
                ),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: Text(
                  id == null ? l.exerciseBackToList : l.exerciseBackToExercise,
                ),
              ),
            ),
            const SizedBox(height: 8),
            content,
          ],
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text, {this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        const SizedBox(height: 32),
        const Icon(Icons.search_off, size: 40, color: AppTokens.textSubtle),
        const SizedBox(height: 12),
        Text(text),
        if (onRetry != null) ...[
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onRetry, child: Text(l.retry)),
        ],
      ],
    );
  }
}

class _ExerciseForm extends ConsumerStatefulWidget {
  const _ExerciseForm({this.initial});

  final Exercise? initial;

  @override
  ConsumerState<_ExerciseForm> createState() => _ExerciseFormState();
}

class _ExerciseFormState extends ConsumerState<_ExerciseForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _instructions = TextEditingController(
    text: widget.initial?.instructions,
  );
  late MuscleGroup? _primary = widget.initial?.primaryMuscleGroup;
  late Equipment? _equipment = widget.initial?.equipment;
  late final Set<MuscleGroup> _secondary = {
    ...?widget.initial?.secondaryMuscleGroups,
  };
  bool _submitting = false;
  bool _primaryMissing = false;
  ApiError? _error;

  @override
  void dispose() {
    _name.dispose();
    _instructions.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_submitting) return;
    final valid = _form.currentState!.validate();
    final primary = _primary;
    setState(() => _primaryMissing = primary == null);
    if (!valid || primary == null) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final id = widget.initial?.id;
    final body = ExerciseRequest(
      name: _name.text.trim(),
      primaryMuscleGroup: primary,
      secondaryMuscleGroups: [
        for (final m in MuscleGroup.values)
          if (_secondary.contains(m)) m,
      ],
      equipment: _equipment,
      instructions: _instructions.text,
    );
    try {
      final repo = ref.read(exercisesRepositoryProvider);
      final saved = id == null
          ? await repo.create(body)
          : await repo.update(id, body);
      ref.invalidate(exerciseListProvider);
      ref.invalidate(exerciseProvider(saved.id));
      if (mounted) context.go(Routes.coachExercise(saved.id));
    } on ApiError catch (e) {
      if (mounted) setState(() => _error = e);
    } catch (_) {
      if (mounted) setState(() => _error = const ApiError(code: 'UNKNOWN'));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// Drops the server error of [field] once the user edits it (call inside
  /// setState).
  void _clearError(String field) {
    final e = _error;
    if (e == null) return;
    final rest = e.fieldErrors.where((x) => x.field != field).toList();
    if (rest.length == e.fieldErrors.length) return;
    _error = rest.isEmpty
        ? null
        : ApiError(status: e.status, code: e.code, fieldErrors: rest);
  }

  String? _fieldError(AppLocalizations l, String field) {
    final match = _error?.fieldErrors.where((e) => e.field == field);
    return match == null || match.isEmpty
        ? null
        : fieldErrorMessage(l, match.first.code);
  }

  String? _validateName(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'REQUIRED';
    if (t.length > _maxName) return 'TOO_LONG';
    return null;
  }

  String? _validateInstructions(String? v) =>
      (v?.length ?? 0) > _maxInstructions ? 'TOO_LONG' : null;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final error = _error;
    final formError = error != null && error.fieldErrors.isEmpty
        ? errorMessage(l, error)
        : null;
    final muscles = [
      for (final m in MuscleGroup.values)
        if (m != MuscleGroup.$unknown) m,
    ];
    final equipment = [
      for (final e in Equipment.values)
        if (e != Equipment.$unknown) e,
    ];
    return Form(
      key: _form,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.initial == null
                  ? l.exerciseFormNewTitle
                  : l.exerciseFormEditTitle,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            if (formError != null) ...[
              FormErrorBanner(formError),
              const SizedBox(height: 16),
            ],
            AppTextField(
              label: l.exerciseFieldName,
              controller: _name,
              onChanged: (_) => setState(() => _clearError('name')),
              validator: _validateName,
              errorText: _fieldError(l, 'name'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<MuscleGroup>(
              initialValue: _primary,
              decoration: InputDecoration(
                labelText: l.exerciseFieldPrimary,
                errorText: _primaryMissing
                    ? l.error_REQUIRED
                    : _fieldError(l, 'primaryMuscleGroup'),
              ),
              items: [
                for (final m in muscles)
                  DropdownMenuItem(
                    value: m,
                    child: Text(muscleGroupLabel(l, m)),
                  ),
              ],
              onChanged: (m) => setState(() {
                _primary = m;
                _primaryMissing = false;
                _secondary.remove(m);
                _clearError('primaryMuscleGroup');
                _clearError('secondaryMuscleGroups');
              }),
            ),
            const SizedBox(height: 16),
            Text(
              l.exerciseFieldSecondary,
              style: Theme.of(context).textTheme.bodyMedium!.muted,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in muscles)
                  if (m != _primary)
                    FilterChip(
                      label: Text(muscleGroupLabel(l, m)),
                      selected: _secondary.contains(m),
                      onSelected: (on) => setState(() {
                        on ? _secondary.add(m) : _secondary.remove(m);
                        _clearError('secondaryMuscleGroups');
                      }),
                    ),
              ],
            ),
            if (_fieldError(l, 'secondaryMuscleGroups') case final msg?)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  msg,
                  style: Theme.of(context).textTheme.bodyMedium!
                      .copyWith(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Equipment?>(
              initialValue: _equipment,
              decoration: InputDecoration(
                labelText: l.exerciseFieldEquipment,
                errorText: _fieldError(l, 'equipment'),
              ),
              items: [
                DropdownMenuItem<Equipment?>(
                  value: null,
                  child: Text(l.exerciseEquipmentNone),
                ),
                for (final e in equipment)
                  DropdownMenuItem<Equipment?>(
                    value: e,
                    child: Text(equipmentLabel(l, e)),
                  ),
              ],
              onChanged: (e) => setState(() {
                _equipment = e;
                _clearError('equipment');
              }),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _instructions,
              onChanged: (_) => setState(() => _clearError('instructions')),
              minLines: 4,
              maxLines: 12,
              keyboardType: TextInputType.multiline,
              validator: (v) {
                final code = _validateInstructions(v);
                return code == null ? null : fieldErrorMessage(l, code);
              },
              decoration: InputDecoration(
                labelText: l.exerciseFieldInstructions,
                alignLabelWithHint: true,
                errorText: _fieldError(l, 'instructions'),
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: _submitting ? null : _save,
                child: _submitting
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l.exerciseSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
