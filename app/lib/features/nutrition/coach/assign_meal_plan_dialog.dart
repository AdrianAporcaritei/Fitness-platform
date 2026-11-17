import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/time.dart';
import '../../coach/workouts/calendar/calendar_dates.dart';
import '../../coach/workouts/calendar/client_picker_field.dart';
import '../client_plans/client_meal_plans_repository.dart';

/// Below this width the dialog fills the screen.
const _fullScreenBelow = 700.0;
const _defaultLength = 28;
const _maxLength = 90;

/// Assigns the meal-plan [template] to an ACTIVE client from a start date for
/// a number of days. Returns the created client plan, or null when closed
/// without assigning.
Future<ClientMealPlan?> showAssignMealPlanDialog(
  BuildContext context, {
  required MealPlan template,
}) {
  final fullScreen = MediaQuery.sizeOf(context).width < _fullScreenBelow;
  final body = AssignMealPlanDialog(template: template);
  return showDialog<ClientMealPlan>(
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

class AssignMealPlanDialog extends ConsumerStatefulWidget {
  const AssignMealPlanDialog({super.key, required this.template});

  final MealPlan template;

  @override
  ConsumerState<AssignMealPlanDialog> createState() =>
      _AssignMealPlanDialogState();
}

class _AssignMealPlanDialogState extends ConsumerState<AssignMealPlanDialog> {
  late DateTime _start;
  final _length = TextEditingController(text: '$_defaultLength');
  ClientChoice? _client;
  var _submitting = false;
  ApiError? _error;

  @override
  void initState() {
    super.initState();
    _start = addDays(dateOnly(ref.read(nowProvider)()), 1);
  }

  @override
  void dispose() {
    _length.dispose();
    super.dispose();
  }

  /// The typed length, or null when it is not an integer from 1 to 90.
  int? get _lengthValue {
    final n = int.tryParse(_length.text.trim());
    return n != null && n >= 1 && n <= _maxLength ? n : null;
  }

  Future<void> _pickDate() async {
    final today = dateOnly(ref.read(nowProvider)());
    final picked = await showDatePicker(
      context: context,
      initialDate: _start.isBefore(today) ? today : _start,
      firstDate: today,
      lastDate: addDays(today, 365 * 2),
    );
    if (picked != null && mounted) {
      setState(() {
        _start = dateOnly(picked);
        _error = null;
      });
    }
  }

  Future<void> _submit() async {
    final client = _client;
    final length = _lengthValue;
    if (_submitting || client == null || length == null) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    // The dialog is gone by the time the snackbar action runs.
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final l = AppLocalizations.of(context);
    try {
      final plan = await ref
          .read(clientMealPlansRepositoryProvider)
          .assign(
            widget.template.id,
            AssignMealPlanRequest(
              clientId: client.id,
              startDate: _start,
              lengthDays: length,
            ),
          );
      ref.invalidate(clientMealPlansProvider(client.id));
      navigator.pop(plan);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l.mealAssigned(client.name)),
            action: SnackBarAction(
              label: l.mealAssignedView,
              // Task 7 points this at the client's meals page.
              onPressed: () => router.go(Routes.coachClient(client.id)),
            ),
          ),
        );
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
    final error = _error;
    final dateCode = error?.fieldCode('startDate');
    final pastError = dateCode != null;
    final errorStyle = TextStyle(color: theme.colorScheme.error);
    final VoidCallback? close = _submitting
        ? null
        : () => Navigator.of(context).pop();

    return PopScope(
      canPop: !_submitting,
      child: Padding(
        key: const Key('assign-meal-dialog'),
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
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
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
                      onChanged: (c) => setState(() {
                        _client = c;
                        _error = null;
                      }),
                    ),
                    const SizedBox(height: 16),
                    Text(l.mealAssignStart, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      key: const Key('assign-start'),
                      onPressed: _submitting ? null : _pickDate,
                      icon: const Icon(Icons.event_outlined, size: 18),
                      label: Text(DateFormat.yMMMEd(locale).format(_start)),
                    ),
                    if (pastError)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          fieldErrorMessage(l, dateCode),
                          key: const Key('assign-start-error'),
                          style: errorStyle,
                        ),
                      ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('assign-length'),
                      controller: _length,
                      enabled: !_submitting,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      autovalidateMode: AutovalidateMode.always,
                      decoration: InputDecoration(
                        labelText: l.mealAssignLength,
                      ),
                      validator: (_) => _lengthValue == null
                          ? l.mealAssignLengthInvalid
                          : null,
                      onChanged: (_) => setState(() => _error = null),
                    ),
                    if (error != null && !pastError)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(errorMessage(l, error), style: errorStyle),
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
                  key: const Key('assign-submit'),
                  onPressed:
                      _client != null && _lengthValue != null && !_submitting
                      ? _submit
                      : null,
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
