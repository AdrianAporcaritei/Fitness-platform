import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';

/// Frame of the account dialogs: [title], [child] (which scrolls when the
/// screen is too short for it) and [actions]. While [busy], neither Escape nor
/// Back closes it.
class AccountDialog extends StatelessWidget {
  const AccountDialog({
    super.key,
    required this.title,
    required this.busy,
    required this.child,
    required this.actions,
  });

  final String title;
  final bool busy;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !busy,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                Flexible(child: SingleChildScrollView(child: child)),
                const SizedBox(height: 16),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  overflowAlignment: OverflowBarAlignment.end,
                  spacing: 8,
                  overflowSpacing: 8,
                  children: actions,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Closes an [AccountDialog] without saving; off while [busy].
class AccountDialogCancel extends StatelessWidget {
  const AccountDialogCancel({super.key, required this.busy});

  final bool busy;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: busy ? null : () => Navigator.of(context).pop(),
    style: TextButton.styleFrom(foregroundColor: AppTokens.textMuted),
    child: Text(AppLocalizations.of(context).cancel),
  );
}

/// Saves an [AccountDialog]; a spinner while [busy].
class AccountDialogSave extends StatelessWidget {
  const AccountDialogSave({
    super.key,
    required this.busy,
    required this.onPressed,
  });

  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : onPressed,
    child: busy
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(AppLocalizations.of(context).save),
  );
}
