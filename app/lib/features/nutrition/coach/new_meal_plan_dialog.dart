import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/form_error_banner.dart';
import '../../client_profile/server_errors.dart';
import '../meal_plans/meal_plan_labels.dart';
import '../meal_plans/meal_plans_repository.dart';

const _maxNameLength = 120;
const _maxDescriptionLength = 2000;
const _defaultCycleDays = 7;
const _maxCycleDays = 14;

/// Asks for the name, description and cycle length of a new template.
/// Returns the created plan, or null when cancelled.
Future<MealPlan?> showNewMealPlanDialog(BuildContext context) =>
    showDialog<MealPlan>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _NewMealPlanDialog(),
    );

class _NewMealPlanDialog extends ConsumerStatefulWidget {
  const _NewMealPlanDialog();

  @override
  ConsumerState<_NewMealPlanDialog> createState() => _NewMealPlanDialogState();
}

class _NewMealPlanDialogState extends ConsumerState<_NewMealPlanDialog> {
  static const _visibleFields = {'name', 'description', 'cycleDays'};

  final _form = GlobalKey<FormState>();
  final _server = ServerErrors();
  final _name = TextEditingController();
  final _description = TextEditingController();
  int _cycleDays = _defaultCycleDays;
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(_server.clear);
    if (!_form.currentState!.validate()) return;
    setState(() => _submitting = true);
    final l = AppLocalizations.of(context);
    final description = _description.text.trim();
    final body = MealPlanCreateRequest(
      name: _name.text.trim(),
      cycleDays: _cycleDays,
      description: description.isEmpty ? null : description,
    );
    try {
      final saved = await ref.read(mealPlansRepositoryProvider).create(body);
      if (!mounted) return;
      ref.invalidate(mealPlanListProvider);
      Navigator.of(context).pop(saved);
    } on ApiError catch (e) {
      if (mounted) setState(() => _server.set(l, e, _visibleFields));
    } catch (_) {
      if (mounted) {
        setState(
          () => _server.set(l, const ApiError(code: 'UNKNOWN'), _visibleFields),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final banner = _server.banner;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.mealPlanNew,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                if (banner != null) ...[
                  FormErrorBanner(banner),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _name,
                  // Allow a little over the limit so the validator can show
                  // TOO_LONG; the counter is hidden.
                  maxLength: _maxNameLength + 20,
                  onChanged: (_) => setState(() => _server.clearField('name')),
                  validator: (text) {
                    final t = text?.trim() ?? '';
                    if (t.isEmpty) return fieldErrorMessage(l, 'REQUIRED');
                    return t.length > _maxNameLength
                        ? fieldErrorMessage(l, 'TOO_LONG')
                        : null;
                  },
                  decoration: InputDecoration(
                    labelText: l.mealPlanName,
                    counterText: '',
                    errorText: _server.field(l, 'name'),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  minLines: 2,
                  maxLines: 4,
                  onChanged: (_) =>
                      setState(() => _server.clearField('description')),
                  validator: (text) =>
                      (text?.trim().length ?? 0) > _maxDescriptionLength
                      ? fieldErrorMessage(l, 'TOO_LONG')
                      : null,
                  decoration: InputDecoration(
                    labelText: l.mealPlanDescription,
                    errorText: _server.field(l, 'description'),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  initialValue: _cycleDays,
                  decoration: InputDecoration(
                    labelText: l.mealPlanCycleDays,
                    errorText: _server.field(l, 'cycleDays'),
                  ),
                  items: [
                    for (var n = 1; n <= _maxCycleDays; n++)
                      DropdownMenuItem(
                        value: n,
                        child: Text(mealPlanDaysLabel(l, n)),
                      ),
                  ],
                  onChanged: (v) => setState(() {
                    _cycleDays = v ?? _defaultCycleDays;
                    _server.clearField('cycleDays');
                  }),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTokens.textMuted,
                      ),
                      child: Text(l.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _submitting ? null : _submit,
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
      ),
    );
  }
}
