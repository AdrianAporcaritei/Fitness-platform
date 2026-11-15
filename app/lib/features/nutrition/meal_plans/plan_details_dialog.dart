import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/api_error.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/form_error_banner.dart';
import '../../client_profile/server_errors.dart';
import 'meal_plans_repository.dart';

const _maxNameLength = 120;
const _maxDescriptionLength = 2000;

/// Edits a template's name and description. Returns true once saved (the
/// plan providers are refreshed), false when cancelled.
Future<bool> showPlanDetailsDialog(BuildContext context, MealPlan plan) async {
  final saved = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _PlanDetailsDialog(plan: plan),
  );
  return saved ?? false;
}

class _PlanDetailsDialog extends ConsumerStatefulWidget {
  const _PlanDetailsDialog({required this.plan});

  final MealPlan plan;

  @override
  ConsumerState<_PlanDetailsDialog> createState() => _PlanDetailsDialogState();
}

class _PlanDetailsDialogState extends ConsumerState<_PlanDetailsDialog> {
  static const _visibleFields = {'name', 'description'};

  final _form = GlobalKey<FormState>();
  final _server = ServerErrors();
  late final _name = TextEditingController(text: widget.plan.name);
  late final _description = TextEditingController(
    text: widget.plan.description ?? '',
  );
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
    final body = MealPlanDetailsRequest(
      name: _name.text.trim(),
      description: description.isEmpty ? null : description,
    );
    try {
      await ref
          .read(mealPlansRepositoryProvider)
          .updateDetails(widget.plan.id, body);
      if (!mounted) return;
      ref.invalidate(mealPlanProvider(widget.plan.id));
      ref.invalidate(mealPlanListProvider);
      Navigator.of(context).pop(true);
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
                  l.mealPlanEditDetails,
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
