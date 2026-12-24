import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/app_snack.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/password_confirm_dialog.dart';
import 'admin_repository.dart';
import 'admin_status_badge.dart';
import 'admin_users_page.dart' show formatAdminDate;

/// One coach or client account and the actions its status allows.
class AdminAccountPage extends ConsumerStatefulWidget {
  const AdminAccountPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<AdminAccountPage> createState() => _AdminAccountPageState();
}

class _AdminAccountPageState extends ConsumerState<AdminAccountPage> {
  /// An action is running; further actions wait for it.
  bool _busy = false;

  Future<void> _suspend(AdminUser user) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.adminSuspendTitle('${user.firstName} ${user.lastName}'),
      body: user.role == AdminUserRole.coach
          ? l.adminSuspendCoachBody
          : l.adminSuspendBody,
      confirmLabel: l.adminSuspend,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _run((repository) => repository.suspend(user.id));
  }

  Future<void> _reactivate(AdminUser user) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.adminReactivateTitle('${user.firstName} ${user.lastName}'),
      body: l.adminReactivateBody,
      confirmLabel: l.adminReactivate,
      cancelLabel: l.cancel,
    );
    if (!confirmed || !mounted) return;
    await _run((repository) => repository.reactivate(user.id));
  }

  Future<void> _resend(AdminUser user) => _run((repository) async {
    await repository.resendVerification(user.id);
    return null;
  }, done: AppLocalizations.of(context).adminResent);

  Future<void> _delete(AdminUser user) {
    final l = AppLocalizations.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    return PasswordConfirmDialog(
      title: l.adminDeleteTitle('${user.firstName} ${user.lastName}'),
      body: [
        Text(user.email),
        const SizedBox(height: 12),
        Text(l.adminDeleteBody),
      ],
      confirmLabel: l.deleteAccountConfirmButton,
      onConfirm: (password) async {
        try {
          await container
              .read(adminRepositoryProvider)
              .deleteClient(user.id, password);
        } on ApiError catch (e) {
          // Already gone, for example when the answer to an earlier try was
          // lost.
          if (e.code != 'USER_NOT_FOUND') rethrow;
        }
      },
      onDone: () {
        container.invalidate(adminUsersProvider);
        container.invalidate(adminOverviewProvider);
        if (!mounted) return;
        showAppSnack(context, l.adminDeleted, kind: SnackKind.success);
        context.go(Routes.adminClients);
      },
    ).show(context);
  }

  /// Runs [action] and shows the account it returns; loads it again when it
  /// returns none, or when it fails: a request that timed out may still have
  /// been applied.
  Future<void> _run(
    Future<AdminUser?> Function(AdminRepository repository) action, {
    String? done,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l = AppLocalizations.of(context);
    // Outlives this page, so everything is refreshed even if it is left: the
    // admin may already be back on this account or a list.
    final container = ProviderScope.containerOf(context, listen: false);
    final account = adminUserProvider(widget.id);
    void refreshLists() {
      container.invalidate(adminUsersProvider);
      container.invalidate(adminOverviewProvider);
    }

    try {
      final user = await action(container.read(adminRepositoryProvider));
      refreshLists();
      if (user == null || !mounted) {
        container.invalidate(account);
      } else {
        ref.read(account.notifier).replace(user);
      }
      if (!mounted) return;
      if (done != null) showAppSnack(context, done, kind: SnackKind.success);
    } catch (e) {
      refreshLists();
      container.invalidate(account);
      if (!mounted) return;
      // A missing account is explained by the page itself.
      if (e is! ApiError || e.code != 'USER_NOT_FOUND') {
        showAppSnack(
          context,
          detailedErrorMessage(l, e),
          kind: SnackKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final provider = adminUserProvider(widget.id);
    final result = ref.watch(provider);
    final user = result.value;
    final error = result.hasError && !result.isLoading ? result.error : null;
    final gone = error is ApiError && error.code == 'USER_NOT_FOUND';
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 24, gutter, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: _BackLink(role: user?.role),
            ),
            const SizedBox(height: 12),
            if (error != null) ...[
              Text(detailedErrorMessage(l, error), textAlign: TextAlign.center),
              if (!gone) ...[
                const SizedBox(height: 16),
                Center(
                  child: OutlinedButton(
                    onPressed: () => ref.invalidate(provider),
                    child: Text(l.retry),
                  ),
                ),
              ],
            ] else if (user == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              Text(
                '${user.firstName} ${user.lastName}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              _Fields(user),
              const SizedBox(height: 20),
              _actions(l, user, enabled: !_busy && !result.isLoading),
            ],
          ],
        );
      },
    );
  }

  Widget _actions(AppLocalizations l, AdminUser user, {required bool enabled}) {
    final status = user.status;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        if (status == AdminUserStatus.pending)
          OutlinedButton(
            onPressed: enabled ? () => _resend(user) : null,
            child: Text(l.adminResend),
          ),
        if (status == AdminUserStatus.pending ||
            status == AdminUserStatus.active)
          OutlinedButton(
            onPressed: enabled ? () => _suspend(user) : null,
            child: Text(l.adminSuspend),
          ),
        if (status == AdminUserStatus.suspended)
          FilledButton(
            onPressed: enabled ? () => _reactivate(user) : null,
            child: Text(l.adminReactivate),
          ),
        if (user.role == AdminUserRole.client)
          OutlinedButton(
            onPressed: enabled ? () => _delete(user) : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTokens.errorText,
              side: const BorderSide(color: AppTokens.errorBorder),
            ),
            child: Text(l.deleteAccountTitle),
          ),
      ],
    );
  }
}

/// Back to the list of [role]; the coaches when it is unknown.
class _BackLink extends StatelessWidget {
  const _BackLink({required this.role});

  final AdminUserRole? role;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final clients = role == AdminUserRole.client;
    return TextButton.icon(
      onPressed: () =>
          context.go(clients ? Routes.adminClients : Routes.adminCoaches),
      icon: const Icon(Icons.arrow_back, size: 18),
      label: Text(clients ? l.adminClients : l.adminCoaches),
    );
  }
}

/// Every account field besides the name.
class _Fields extends StatelessWidget {
  const _Fields(this.user);

  final AdminUser user;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final verified = user.emailVerifiedAt;
    final fields = <(String, Widget)>[
      (l.emailLabel, Text(user.email)),
      (
        l.adminRole,
        Text(switch (user.role) {
          AdminUserRole.coach => l.roleCoach,
          AdminUserRole.client => l.roleClient,
          AdminUserRole.$unknown => '—',
        }),
      ),
      (l.clientsColumnStatus, AdminStatusBadge(user.status)),
      (
        l.adminLanguage,
        Text(switch (user.locale) {
          'ro' => l.adminLanguageRo,
          'en' => l.adminLanguageEn,
          final other => other,
        }),
      ),
      (l.adminSignedUp, Text(formatAdminDate(context, user.createdAt))),
      (
        l.emailConfirmedTitle,
        Text(
          verified == null
              ? l.adminNotConfirmed
              : formatAdminDate(context, verified),
        ),
      ),
      (l.adminLastActive, Text(formatAdminDate(context, user.lastActiveAt))),
      if (user.role == AdminUserRole.coach)
        (l.adminClients, Text('${user.clientCount ?? 0}')),
      if (user.role == AdminUserRole.client)
        (l.adminCurrentCoach, _CoachLink(user.currentCoach)),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          for (final (label, value) in fields)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: textTheme.labelMedium!.subtle),
                const SizedBox(height: 4),
                value,
              ],
            ),
        ],
      ),
    );
  }
}

/// The current coach, linking to their account, with the relationship status.
class _CoachLink extends StatelessWidget {
  const _CoachLink(this.coach);

  final AdminCurrentCoach? coach;

  @override
  Widget build(BuildContext context) {
    final coach = this.coach;
    if (coach == null) return Text(AppLocalizations.of(context).adminNoCoach);
    return Wrap(
      spacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TextButton(
          onPressed: () => context.go(Routes.adminUser(coach.id)),
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          child: Text('${coach.firstName} ${coach.lastName}'),
        ),
        AdminRelationshipBadge(coach.relationshipStatus),
      ],
    );
  }
}
