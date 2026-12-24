import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_error_banner.dart';
import 'admin_repository.dart';
import 'admin_two_factor_state.dart';

/// Loads the state again after a failed change, which may still have been
/// applied. Returns whether two-factor login is on for [userId], or null when
/// that could not be loaded, or someone else is signed in by now.
Future<bool?> reloadTwoFactor(
  ProviderContainer container,
  String? userId,
) async {
  bool sameUser() => container.read(signedInUserIdProvider) == userId;
  if (!sameUser()) return null;
  // Keeps it alive while loading: its page may have been left by now.
  final alive = container.listen(adminTwoFactorProvider, (_, _) {});
  try {
    final status = await container.refresh(adminTwoFactorProvider.future);
    return sameUser() ? status.enabled : null;
  } catch (_) {
    return null;
  } finally {
    alive.close();
  }
}

ApiError asApiError(Object e) =>
    e is ApiError ? e : const ApiError(code: 'UNKNOWN');

/// Whether the change may have been made although it failed with [error]: no
/// answer, or a failure on the server's side.
bool mayHaveApplied(ApiError error) => switch (error.status) {
  null => true,
  final status => status >= 500,
};

/// Whether [error] is shown on the password field.
bool isPasswordError(ApiError? error) =>
    error != null &&
    (error.code == 'INVALID_CURRENT_PASSWORD' ||
        error.fieldCode('password') != null);

/// The message for the password field, or null when [error] is not about it.
String? _passwordError(AppLocalizations l, ApiError error) {
  if (error.code == 'INVALID_CURRENT_PASSWORD') return errorMessage(l, error);
  final code = error.fieldCode('password');
  return code == null ? null : fieldErrorMessage(l, code);
}

/// Frame of the two-factor dialogs. While [canClose] is false, neither Escape
/// nor Back closes it, and no route change leaves the page under it.
class TwoFactorDialogFrame extends ConsumerStatefulWidget {
  const TwoFactorDialogFrame({
    super.key,
    required this.title,
    required this.canClose,
    required this.codesAtRisk,
    this.error,
    required this.children,
  });

  final String title;
  final bool canClose;

  /// Backup codes are on their way or shown: closing or reloading the browser
  /// tab asks first.
  final bool codesAtRisk;

  /// Shown above [children], unless it belongs to the password field.
  final ApiError? error;
  final List<Widget> children;

  @override
  ConsumerState<TwoFactorDialogFrame> createState() =>
      _TwoFactorDialogFrameState();
}

class _TwoFactorDialogFrameState extends ConsumerState<TwoFactorDialogFrame> {
  /// Kept from [initState]: `ref` cannot be used in [dispose].
  late final TwoFactorHold _hold;

  @override
  void initState() {
    super.initState();
    _hold = ref.read(twoFactorHoldProvider);
    _updateHold();
  }

  @override
  void didUpdateWidget(TwoFactorDialogFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateHold();
  }

  void _updateHold() =>
      _hold.set(active: !widget.canClose, warnOnTabClose: widget.codesAtRisk);

  @override
  void dispose() {
    _hold.set(active: false, warnOnTabClose: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = widget.error;
    return PopScope(
      canPop: widget.canClose,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                if (error != null && !isPasswordError(error)) ...[
                  FormErrorBanner(detailedErrorMessage(l, error)),
                  const SizedBox(height: 16),
                ],
                ...widget.children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The admin's own password; shows [error] when it is about the password.
class TwoFactorPasswordField extends StatelessWidget {
  const TwoFactorPasswordField({
    super.key,
    required this.controller,
    required this.enabled,
    this.error,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final bool enabled;
  final ApiError? error;
  final void Function(String)? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = this.error;
    return AppTextField(
      label: l.deleteAccountPasswordLabel,
      controller: controller,
      obscure: true,
      enabled: enabled,
      autofillHints: const [AutofillHints.password],
      errorText: error == null ? null : _passwordError(l, error),
      onSubmitted: onSubmitted,
    );
  }
}

/// The buttons of a step. While [busy], both are disabled and the main one
/// shows a spinner; it is also disabled without [onPressed].
class TwoFactorDialogButtons extends StatelessWidget {
  const TwoFactorDialogButtons({
    super.key,
    this.secondaryLabel,
    this.onSecondary,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.destructive = false,
  });

  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final secondaryLabel = this.secondaryLabel;
    return OverflowBar(
      alignment: MainAxisAlignment.end,
      overflowAlignment: OverflowBarAlignment.end,
      spacing: 8,
      overflowSpacing: 8,
      children: [
        if (secondaryLabel != null)
          TextButton(
            onPressed: busy ? null : onSecondary,
            style: TextButton.styleFrom(foregroundColor: AppTokens.textMuted),
            child: Text(secondaryLabel),
          ),
        FilledButton(
          onPressed: busy ? null : onPressed,
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: AppTokens.errorSurface,
                  foregroundColor: AppTokens.errorText,
                  side: const BorderSide(color: AppTokens.errorBorder),
                )
              : null,
          child: busy
              ? Semantics(
                  label: label,
                  child: const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : Text(label),
        ),
      ],
    );
  }
}

/// Copies [text]; says so on the button for two seconds, or below it that the
/// browser refused. Screen readers are told either way.
class TwoFactorCopyButton extends StatefulWidget {
  const TwoFactorCopyButton({
    super.key,
    required this.label,
    required this.text,
  });

  final String label;
  final String text;

  @override
  State<TwoFactorCopyButton> createState() => _TwoFactorCopyButtonState();
}

class _TwoFactorCopyButtonState extends State<TwoFactorCopyButton> {
  bool _copied = false;
  bool _failed = false;
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  void _announce(String message) => SemanticsService.sendAnnouncement(
    View.of(context),
    message,
    Directionality.of(context),
  );

  Future<void> _copy() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.text));
    } on PlatformException {
      if (!mounted) return;
      setState(() => _failed = true);
      _announce(AppLocalizations.of(context).adminTwoFactorCopyFailed);
      return;
    }
    if (!mounted) return;
    setState(() {
      _copied = true;
      _failed = false;
    });
    _announce(AppLocalizations.of(context).linkCopied);
    _reset?.cancel();
    _reset = Timer(
      const Duration(seconds: 2),
      () => setState(() => _copied = false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        OutlinedButton.icon(
          onPressed: _copy,
          icon: Icon(_copied ? Icons.check : Icons.copy, size: 18),
          label: Text(_copied ? l.linkCopied : widget.label),
        ),
        if (_failed) ...[
          const SizedBox(height: 8),
          Text(
            l.adminTwoFactorCopyFailed,
            style: const TextStyle(color: AppTokens.errorText),
          ),
        ],
      ],
    );
  }
}

/// Content of a step that ends the dialog with [messages] and Close.
class TwoFactorEndStep extends StatelessWidget {
  const TwoFactorEndStep(this.messages, {super.key});

  final List<String> messages;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final message in messages) ...[
        Text(message),
        const SizedBox(height: 16),
      ],
      TwoFactorDialogButtons(
        label: AppLocalizations.of(context).adminTwoFactorClose,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  );
}

/// The backup codes, shown only this once: Close needs the checkbox.
class TwoFactorBackupCodesStep extends StatefulWidget {
  const TwoFactorBackupCodesStep(this.codes, {super.key});

  final List<String> codes;

  @override
  State<TwoFactorBackupCodesStep> createState() =>
      _TwoFactorBackupCodesStepState();
}

class _TwoFactorBackupCodesStepState extends State<TwoFactorBackupCodesStep> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.adminTwoFactorCodesText),
        const SizedBox(height: 16),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppTokens.surface2,
            border: Border.all(color: AppTokens.borderStrong),
            borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              alignment: WrapAlignment.spaceEvenly,
              spacing: 16,
              runSpacing: 10,
              children: [for (final code in widget.codes) SelectableText(code)],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: TwoFactorCopyButton(
            label: l.adminTwoFactorCopyCodes,
            text: widget.codes.join('\n'),
          ),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          value: _saved,
          onChanged: (v) => setState(() => _saved = v ?? false),
          title: Text(l.adminTwoFactorSaved),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 16),
        TwoFactorDialogButtons(
          label: l.adminTwoFactorClose,
          onPressed: _saved ? () => Navigator.of(context).pop() : null,
        ),
      ],
    );
  }
}
