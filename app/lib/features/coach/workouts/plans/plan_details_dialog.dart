import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/app_localizations.dart';
import 'plans_repository.dart';

/// Asks for the name and description of a plan: creates one when [plan] is
/// null, else updates it. Returns the saved plan, or null when cancelled.
Future<WorkoutPlan?> showPlanDetailsDialog(
  BuildContext context, {
  WorkoutPlan? plan,
}) => showDialog<WorkoutPlan>(
  context: context,
  builder: (_) => PlanDetailsDialog(plan: plan),
);

class PlanDetailsDialog extends ConsumerStatefulWidget {
  const PlanDetailsDialog({super.key, this.plan});

  final WorkoutPlan? plan;

  @override
  ConsumerState<PlanDetailsDialog> createState() => _PlanDetailsDialogState();
}

class _PlanDetailsDialogState extends ConsumerState<PlanDetailsDialog> {
  late final _name = TextEditingController(text: widget.plan?.name);
  late final _description = TextEditingController(
    text: widget.plan?.description,
  );
  var _submitting = false;
  ApiError? _error;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final body = WorkoutPlanRequest(
      name: _name.text,
      description: _description.text,
    );
    final repo = ref.read(plansRepositoryProvider);
    final plan = widget.plan;
    try {
      final saved = plan == null
          ? await repo.create(body)
          : await repo.update(plan.id, body);
      if (mounted) Navigator.of(context).pop(saved);
    } on ApiError catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = e;
        });
      }
    }
  }

  String? _fieldError(AppLocalizations l, String field) {
    final code = _error?.fieldCode(field);
    return code == null ? null : fieldErrorMessage(l, code);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = _error;
    final formError = error != null && error.fieldErrors.isEmpty
        ? errorMessage(l, error)
        : null;
    return AlertDialog(
      title: Text(
        widget.plan == null ? l.planDetailsTitleNew : l.planDetailsTitleEdit,
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _name,
                autofocus: true,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: l.planName,
                  errorText: _fieldError(l, 'name'),
                  counterText: '',
                ),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _description,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: l.planDescription,
                  errorText: _fieldError(l, 'description'),
                ),
              ),
              if (formError != null) ...[
                const SizedBox(height: 12),
                Text(
                  formError,
                  style: Theme.of(context).textTheme.bodyMedium!
                      .copyWith(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: Text(l.save),
        ),
      ],
    );
  }
}
