import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/text_styles.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/app_snack.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/notice_banner.dart';
import 'admin_repository.dart';

/// The admin's start page: account counts, the coach signup switch
/// and a reminder to turn two-factor login on.
class AdminOverviewPage extends ConsumerWidget {
  const AdminOverviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final result = ref.watch(adminOverviewProvider);
    final overview = result.value;
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 24, gutter, 32),
          children: [
            Text(
              l.adminOverview,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            const _TwoFactorReminder(),
            if (result.hasError && !result.isLoading) ...[
              Text(
                detailedErrorMessage(l, result.error!),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Center(
                child: OutlinedButton(
                  onPressed: () => ref.invalidate(adminOverviewProvider),
                  child: Text(l.retry),
                ),
              ),
            ] else if (overview == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              _Counts(overview: overview),
              const SizedBox(height: 24),
              _SignupSwitch(enabled: overview.coachSignupEnabled),
            ],
          ],
        );
      },
    );
  }
}

/// Links to the Security page while two-factor login is off. Loads on its own:
/// the overview neither waits for it nor shows its errors.
class _TwoFactorReminder extends ConsumerWidget {
  const _TwoFactorReminder();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final off = switch (ref.watch(adminTwoFactorProvider)) {
      AsyncData(:final value) => !value.enabled,
      _ => false,
    };
    if (!off) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: NoticeBanner(
        l.adminTwoFactorReminder,
        action: TextButton(
          onPressed: () => context.go(Routes.adminSecurity),
          child: Text(l.adminTwoFactorReminderAction),
        ),
      ),
    );
  }
}

/// One card per count, three in a row (two when narrow).
class _Counts extends StatelessWidget {
  const _Counts({required this.overview});

  final AdminOverview overview;

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final counts = [
      (l.adminCoaches, overview.coaches),
      (l.adminClients, overview.clients),
      (l.adminSignups7, overview.signupsLast7Days),
      (l.adminSignups30, overview.signupsLast30Days),
      (l.adminPending, overview.pending),
      (l.adminSuspended, overview.suspended),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 3 : 2;
        final width = (constraints.maxWidth - _gap * (columns - 1)) / columns;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final (label, value) in counts)
              SizedBox(
                width: width,
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$value', style: theme.textTheme.displaySmall),
                      const SizedBox(height: 4),
                      Text(label, style: theme.textTheme.bodyMedium?.subtle),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Shows the server's value: it moves once the server has confirmed a change,
/// and follows every reload of the overview.
class _SignupSwitch extends ConsumerStatefulWidget {
  const _SignupSwitch({required this.enabled});

  final bool enabled;

  @override
  ConsumerState<_SignupSwitch> createState() => _SignupSwitchState();
}

class _SignupSwitchState extends ConsumerState<_SignupSwitch> {
  late bool _enabled = widget.enabled;
  bool _busy = false;

  Future<void> _change(bool enabled) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.adminSignupTitle,
      body: enabled ? l.adminSignupOnConfirm : l.adminSignupOffConfirm,
      confirmLabel: enabled ? l.adminSignupOnAction : l.adminSignupOffAction,
      cancelLabel: l.cancel,
    );
    if (!confirmed || !mounted) return;
    // Outlives this page: the admin may leave it and be back before the answer.
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _busy = true);
    try {
      final saved = await ref
          .read(adminRepositoryProvider)
          .setCoachSignup(enabled);
      if (mounted) setState(() => _enabled = saved);
    } catch (e) {
      if (mounted) {
        showAppSnack(
          context,
          detailedErrorMessage(l, e),
          kind: SnackKind.error,
        );
      }
    } finally {
      // Also after a failure: a request that timed out may have been applied.
      container.invalidate(adminOverviewProvider);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    ref.listen(adminOverviewProvider, (_, next) {
      if (next case AsyncData(:final value, isLoading: false)) {
        setState(() => _enabled = value.coachSignupEnabled);
      }
    });
    return AppCard(
      padding: EdgeInsets.zero,
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(l.adminSignupTitle),
        subtitle: Text(l.adminSignupBody),
        value: _enabled,
        onChanged: _busy ? null : _change,
      ),
    );
  }
}
