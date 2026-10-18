import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';
import '../../core/time.dart';
import '../../core/widgets/form_error_banner.dart';
import 'client_profile_repository.dart';
import 'date_picker_form_field.dart';
import 'profile_labels.dart';
import 'server_errors.dart';

const maxHealthNoteLength = 500;

/// Add a health note, or edit [initial] (a full replacement).
class HealthNoteFormDialog extends ConsumerStatefulWidget {
  const HealthNoteFormDialog({super.key, required this.clientId, this.initial});

  final String clientId;
  final HealthNote? initial;

  /// True when the note was saved.
  static Future<bool> show(
    BuildContext context, {
    required String clientId,
    HealthNote? initial,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          HealthNoteFormDialog(clientId: clientId, initial: initial),
    );
    return saved ?? false;
  }

  @override
  ConsumerState<HealthNoteFormDialog> createState() =>
      _HealthNoteFormDialogState();
}

class _HealthNoteFormDialogState extends ConsumerState<HealthNoteFormDialog> {
  static const _visibleFields = {'type', 'description', 'sinceDate'};

  final _form = GlobalKey<FormState>();
  final _server = ServerErrors();
  late final _description = TextEditingController(
    text: widget.initial?.description ?? '',
  );
  late HealthNoteType? _type = widget.initial?.type;
  late DateTime? _since = widget.initial?.sinceDate;
  bool _submitting = false;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  String? _localized(AppLocalizations l, String? code) =>
      code == null ? null : fieldErrorMessage(l, code);

  Future<void> _submit() async {
    if (_submitting) return;
    setState(_server.clear);
    if (!_form.currentState!.validate()) return;
    setState(() => _submitting = true);
    final l = AppLocalizations.of(context);
    final body = SaveHealthNoteRequest(
      type: _type!,
      description: _description.text.trim(),
      sinceDate: _since,
    );
    final repo = ref.read(clientProfileRepositoryProvider);
    try {
      final initial = widget.initial;
      if (initial == null) {
        await repo.createHealthNote(widget.clientId, body);
      } else {
        await repo.updateHealthNote(widget.clientId, initial.id, body);
      }
      if (mounted) Navigator.of(context).pop(true);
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
    final now = ref.read(nowProvider)();
    final today = DateTime(now.year, now.month, now.day);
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
                  widget.initial == null
                      ? l.healthNoteFormTitleAdd
                      : l.healthNoteFormTitleEdit,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                if (banner != null) ...[
                  FormErrorBanner(banner),
                  const SizedBox(height: 16),
                ],
                DropdownButtonFormField<HealthNoteType>(
                  initialValue: _type,
                  isExpanded: true,
                  items: [
                    for (final v in HealthNoteType.$valuesDefined)
                      DropdownMenuItem(
                        value: v,
                        child: Text(healthNoteTypeLabel(l, v)),
                      ),
                  ],
                  onChanged: (v) => setState(() {
                    _type = v;
                    _server.clearField('type');
                  }),
                  validator: (v) =>
                      _localized(l, v == null ? 'REQUIRED' : null),
                  decoration: InputDecoration(
                    labelText: l.healthNoteFieldType,
                    errorText: _server.field(l, 'type'),
                    errorMaxLines: 3,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  minLines: 2,
                  maxLines: 5,
                  maxLength: maxHealthNoteLength,
                  onChanged: (_) =>
                      setState(() => _server.clearField('description')),
                  validator: (v) => _localized(
                    l,
                    v == null || v.trim().isEmpty ? 'REQUIRED' : null,
                  ),
                  decoration: InputDecoration(
                    labelText: l.healthNoteFieldDescription,
                    errorText: _server.field(l, 'description'),
                    errorMaxLines: 3,
                  ),
                ),
                const SizedBox(height: 8),
                DatePickerFormField(
                  label: l.healthNoteFieldSince,
                  value: _since,
                  firstDate: DateTime(1900),
                  lastDate: today,
                  initialPickerDate: today,
                  errorText: _server.field(l, 'sinceDate'),
                  onChanged: (d) => setState(() {
                    _since = d;
                    _server.clearField('sinceDate');
                  }),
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
