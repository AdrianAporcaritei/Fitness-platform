import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ana_fit_lab/core/theme/text_styles.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/time.dart';
import '../calendar/client_picker_field.dart';
import 'client_plan_dates.dart';
import 'monday_picker.dart';
import 'plan_list_query.dart';
import 'plans_repository.dart';

/// Below this width the dialog fills the screen.
const _fullScreenBelow = 700.0;

/// Assigns the [template] to an ACTIVE client from a Monday. Returns the
/// created client plan, or null when closed without assigning.
Future<WorkoutPlan?> showAssignPlanDialog(
  BuildContext context, {
  required WorkoutPlan template,
}) {
  final fullScreen = MediaQuery.sizeOf(context).width < _fullScreenBelow;
  final body = AssignPlanDialog(template: template);
  return showDialog<WorkoutPlan>(
    context: context,
    builder: (_) => fullScreen
        ? Dialog.fullscreen(child: body)
        : Dialog(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: body,
            ),
          ),
  );
}

class AssignPlanDialog extends ConsumerStatefulWidget {
  const AssignPlanDialog({super.key, required this.template});

  final WorkoutPlan template;

  @override
  ConsumerState<AssignPlanDialog> createState() => _AssignPlanDialogState();
}

class _AssignPlanDialogState extends ConsumerState<AssignPlanDialog> {
  late DateTime _start;
  ClientChoice? _client;
  List<WorkoutPlanSummary> _clientPlans = const [];
  var _submitting = false;
  ApiError? _error;

  @override
  void initState() {
    super.initState();
    _start = nextMonday(ref.read(nowProvider)());
  }

  Future<void> _pickClient(ClientChoice? client) async {
    setState(() {
      _client = client;
      _clientPlans = const [];
      _error = null;
    });
    if (client == null) return;
    try {
      final page = await ref
          .read(plansRepositoryProvider)
          .list(PlanListQuery(clients: true, clientId: client.id));
      if (mounted && _client?.id == client.id) {
        setState(() => _clientPlans = page.items);
      }
    } on ApiError {
      // No warning; the server still validates the assignment.
    }
  }

  Future<void> _pickDate() async {
    final picked = await pickMonday(context, initial: _start);
    if (picked != null && mounted) setState(() => _start = picked);
  }

  Future<void> _submit() async {
    final client = _client;
    if (_submitting || client == null) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    try {
      final plan = await ref
          .read(plansRepositoryProvider)
          .assign(widget.template.id, clientId: client.id, startDate: _start);
      navigator.pop(plan);
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = e;
        if (e.code == 'CLIENT_NOT_FOUND') _client = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = const ApiError(code: 'UNKNOWN');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final theme = Theme.of(context);
    final weeks = widget.template.weeks;
    final end = planEndDate(_start, weeks);
    final overlaps = overlappingPlans(_clientPlans, _start, weeks);
    final error = _error;
    final VoidCallback? close = _submitting
        ? null
        : () => Navigator.of(context).pop();

    return PopScope(
      canPop: !_submitting,
      child: Padding(
        key: const Key('assign-dialog'),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.planAssignTitle(widget.template.name),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: close,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.bookClient, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 6),
                    ClientPickerField(
                      fieldKey: const Key('assign-client'),
                      selectedId: _client?.id,
                      selectedName: _client?.name,
                      activeOnly: true,
                      onChanged: _pickClient,
                    ),
                    const SizedBox(height: 16),
                    Text(l.planStartDate, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      key: const Key('assign-start'),
                      onPressed: _submitting ? null : _pickDate,
                      icon: const Icon(Icons.event_outlined, size: 18),
                      label: Text(DateFormat.yMMMEd(locale).format(_start)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.planEndsOn(DateFormat.yMMMEd(locale).format(end)),
                      key: const Key('assign-ends'),
                      style: Theme.of(context).textTheme.bodyMedium!.muted,
                    ),
                    if (overlaps.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          l.planOverlapWarning(
                            overlaps.map((p) => p.name).join(', '),
                          ),
                          key: const Key('assign-overlap'),
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(color: AppTokens.errorText),
                        ),
                      ),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          errorMessage(l, error),
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(color: theme.colorScheme.error),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: close,
                  child: Text(
                    MaterialLocalizations.of(context).cancelButtonLabel,
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _client != null && !_submitting ? _submit : null,
                  child: Text(l.planAssign),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
