import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/generated/export.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/status_badge.dart';
import '../../core/widgets/notice_banner.dart';
import 'admin_repository.dart';
import 'admin_two_factor_action_dialog.dart';
import 'admin_two_factor_setup_dialog.dart';
import 'admin_two_factor_state.dart';

/// The admin's own two-factor login: its state and the actions on it.
class AdminSecurityPage extends ConsumerWidget {
  const AdminSecurityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final result = ref.watch(adminTwoFactorProvider);
    final status = result.value;
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 24, gutter, 32),
          children: [
            Text(
              l.adminSecurity,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            if (result.hasError && !result.isLoading) ...[
              Text(
                detailedErrorMessage(l, result.error!),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Center(
                child: OutlinedButton(
                  onPressed: () => ref.invalidate(adminTwoFactorProvider),
                  child: Text(l.retry),
                ),
              ),
            ] else if (status == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              _TwoFactorCard(status),
          ],
        );
      },
    );
  }
}

class _TwoFactorCard extends ConsumerWidget {
  const _TwoFactorCard(this.status);

  final TwoFactorStatus status;

  /// With this many backup codes or fewer, the page asks for new ones.
  static const _fewCodes = 3;

  void _open(BuildContext context, Widget dialog) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => dialog,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final unseen = ref
        .watch(backupCodesUnseenProvider)
        .contains(ref.watch(signedInUserIdProvider));
    final textTheme = Theme.of(context).textTheme;
    final on = status.enabled;
    final few = status.backupCodesLeft <= _fewCodes;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l.twoFactorTitle, style: textTheme.titleMedium),
              StatusBadge(
                on ? StatusKind.success : StatusKind.neutral,
                on ? l.adminTwoFactorOn : l.adminTwoFactorOff,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(l.adminTwoFactorBody, style: textTheme.bodyMedium?.subtle),
          const SizedBox(height: 16),
          if (on) ...[
            Text(
              l.adminTwoFactorCodesLeft(status.backupCodesLeft),
              style: few ? const TextStyle(color: AppTokens.warning) : null,
            ),
            // Always there: after a reload, nothing else knows that the codes
            // may never have been seen.
            if (status.backupCodesLeft > 0) ...[
              const SizedBox(height: 4),
              Text(
                l.adminTwoFactorNoCodes,
                style: textTheme.bodyMedium?.subtle,
              ),
            ],
            const SizedBox(height: 16),
            if (unseen || few) ...[
              NoticeBanner(
                unseen
                    ? l.adminTwoFactorCodesNotSeen
                    : l.adminTwoFactorFewCodes,
              ),
              const SizedBox(height: 16),
            ],
          ],
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (!on)
                FilledButton(
                  onPressed: () =>
                      _open(context, const AdminTwoFactorSetupDialog()),
                  child: Text(l.adminTwoFactorTurnOn),
                )
              else ...[
                OutlinedButton(
                  onPressed: () => _open(
                    context,
                    const AdminTwoFactorActionDialog(TwoFactorAction.newCodes),
                  ),
                  child: Text(l.adminTwoFactorNewCodes),
                ),
                OutlinedButton(
                  onPressed: () => _open(
                    context,
                    const AdminTwoFactorActionDialog(TwoFactorAction.turnOff),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTokens.errorText,
                    side: const BorderSide(color: AppTokens.errorBorder),
                  ),
                  child: Text(l.adminTwoFactorTurnOff),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
