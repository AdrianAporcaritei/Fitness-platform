import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/avatars.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/form_error_banner.dart';
import '../../core/widgets/user_avatar.dart';
import 'account_dialog.dart';

/// Picks a built-in avatar, or the initials; a choice is saved at once.
class AvatarPickerDialog extends ConsumerStatefulWidget {
  const AvatarPickerDialog({super.key, required this.current});

  /// Key of the avatar in use.
  final String? current;

  @override
  ConsumerState<AvatarPickerDialog> createState() => _AvatarPickerDialogState();
}

class _AvatarPickerDialogState extends ConsumerState<AvatarPickerDialog> {
  bool _saving = false;
  ApiError? _error;

  /// [key]: null for the initials.
  Future<void> _choose(String? key) async {
    if (_saving) return;
    if (key == widget.current) return Navigator.of(context).pop();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          // An empty string removes the avatar; null would leave it.
          .updateMe(UpdateMeRequest(avatar: key ?? ''));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e is ApiError ? e : const ApiError(code: 'UNKNOWN');
      });
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = _error;
    return AccountDialog(
      title: l.avatarPickerTitle,
      busy: _saving,
      actions: [
        AccountDialogCancel(busy: _saving),
        _Initials(
          // Also for a key this app version does not know.
          selected: avatarAsset(widget.current) == null,
          onTap: _saving ? null : () => _choose(null),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error != null) ...[
            FormErrorBanner(errorMessage(l, error)),
            const SizedBox(height: 16),
          ],
          if (_saving) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
          ],
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final key in avatarKeys)
                _Choice(
                  avatar: key,
                  label: avatarLabel(l, key),
                  selected: key == widget.current,
                  onTap: _saving ? null : () => _choose(key),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Use my initials"; a tick marks that the initials are in use.
class _Initials extends StatelessWidget {
  const _Initials({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        child: OutlinedButton.icon(
          key: const ValueKey('avatar-initials'),
          onPressed: onTap,
          icon: selected ? const Icon(Icons.check, size: 18) : null,
          label: Text(AppLocalizations.of(context).avatarUseInitials),
        ),
      ),
    );
  }
}

/// One icon of the grid; an orange ring marks the one in use, a white one the
/// keyboard focus.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.avatar,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String avatar;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      // The label below says the same.
      excludeFromSemantics: true,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          selected: selected,
          label: label,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            // Fills the circle behind the icon, so it shows as a ring.
            focusColor: AppTokens.text,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppTokens.accent : Colors.transparent,
                  width: 3,
                ),
              ),
              child: UserAvatar(name: '', avatar: avatar, radius: 28),
            ),
          ),
        ),
      ),
    );
  }
}
