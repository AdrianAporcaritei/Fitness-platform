import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/api/generated/export.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/app_card.dart';
import 'admin_repository.dart';
import 'admin_status_badge.dart';
import 'admin_user_query.dart';

/// Below this width rows are cards: a table would cut off the status "Email not confirmed".
const _cardsBreakpoint = 920.0;

/// A date in the browser's timezone, or a dash.
String formatAdminDate(BuildContext context, DateTime? value) {
  if (value == null) return '—';
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.yMMMd(locale).format(value.toLocal());
}

/// The coach or client accounts: search, status filter and server-side
/// paging, all kept in the URL ([query]).
class AdminUsersPage extends ConsumerStatefulWidget {
  const AdminUsersPage({super.key, required this.role, required this.query});

  final AdminUserRole role;
  final AdminUserQuery query;

  @override
  ConsumerState<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends ConsumerState<AdminUsersPage> {
  static const _searchDelay = Duration(milliseconds: 300);

  late final _search = TextEditingController(text: widget.query.search);
  Timer? _debounce;

  bool get _coaches => widget.role == AdminUserRole.coach;

  @override
  void didUpdateWidget(AdminUsersPage old) {
    super.didUpdateWidget(old);
    // The URL changed from outside the field (clear filters, back button).
    if (widget.query.search != _search.text && _debounce?.isActive != true) {
      _search.text = widget.query.search;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _show(AdminUserQuery query) {
    final params = query.toQueryParameters();
    context.go(
      Uri(
        path: _coaches ? Routes.adminCoaches : Routes.adminClients,
        queryParameters: params.isEmpty ? null : params,
      ).toString(),
    );
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_searchDelay, () {
      if (mounted) _show(widget.query.withSearch(value));
    });
  }

  void _clearFilters() {
    _debounce?.cancel();
    _search.clear();
    _show(const AdminUserQuery());
  }

  /// An empty page after the last one (or after an emptied list).
  bool _isPastEnd(AdminUserPage page) =>
      page.items.isEmpty &&
      widget.query.page > 0 &&
      widget.query.page >= page.totalPages;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final query = widget.query;
    final provider = adminUsersProvider((widget.role, query));
    final result = ref.watch(provider);

    final page = result.value;
    if (page != null && _isPastEnd(page)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _show(query.withPage(max(0, page.totalPages - 1)));
      });
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < _cardsBreakpoint;
        final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 24, gutter, 32),
          children: [
            _Header(
              title: _coaches ? l.adminCoaches : l.adminClients,
              total: page?.totalItems,
            ),
            const SizedBox(height: 20),
            _Toolbar(
              search: _search,
              status: query.status,
              onSearchChanged: _onSearchChanged,
              onStatusChanged: (s) => _show(query.withStatus(s)),
            ),
            const SizedBox(height: 16),
            if (result.hasError && !result.isLoading)
              _EmptyState(
                icon: Icons.cloud_off_outlined,
                title: l.adminUsersLoadError,
                body: detailedErrorMessage(l, result.error!),
                action: OutlinedButton(
                  onPressed: () => ref.invalidate(provider),
                  child: Text(l.retry),
                ),
              )
            else if (page != null)
              // While the same query reloads, its rows stay visible.
              _buildPage(context, page, narrow)
            else
              const _Spinner(),
          ],
        );
      },
    );
  }

  Widget _buildPage(BuildContext context, AdminUserPage page, bool narrow) {
    final l = AppLocalizations.of(context);
    final query = widget.query;
    if (page.items.isEmpty) {
      if (_isPastEnd(page)) return const _Spinner();
      if (query.hasFilters) {
        return _EmptyState(
          icon: Icons.search_off,
          title: _coaches ? l.adminCoachesNoMatch : l.clientsNoMatchTitle,
          action: OutlinedButton(
            onPressed: _clearFilters,
            child: Text(l.clientsClearFilters),
          ),
        );
      }
      return _EmptyState(
        icon: _coaches ? Icons.sports_outlined : Icons.people_outline,
        title: _coaches ? l.adminCoachesEmpty : l.adminClientsEmpty,
      );
    }

    final first = page.page * page.size + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (narrow)
          for (final user in page.items) _UserCard(user)
        else
          _UserTable(page.items, coaches: _coaches),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              l.clientsRange(
                first,
                first + page.items.length - 1,
                page.totalItems,
              ),
              style: Theme.of(context).textTheme.bodyMedium!.subtle,
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: l.previousPage,
              onPressed: page.page > 0
                  ? () => _show(query.withPage(page.page - 1))
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              tooltip: l.nextPage,
              onPressed: page.page + 1 < page.totalPages
                  ? () => _show(query.withPage(page.page + 1))
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.total});

  final String title;
  final int? total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = this.total;
    return Row(
      children: [
        Flexible(child: Text(title, style: theme.textTheme.headlineSmall)),
        if (total != null) ...[
          const SizedBox(width: 10),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppTokens.surface3,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              child: Text('$total', style: theme.textTheme.bodyMedium!.muted),
            ),
          ),
        ],
      ],
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.search,
    required this.status,
    required this.onSearchChanged,
    required this.onStatusChanged,
  });

  final TextEditingController search;
  final AdminUserStatus? status;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<AdminUserStatus?> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: TextField(
            controller: search,
            onChanged: onSearchChanged,
            maxLength: 100,
            decoration: InputDecoration(
              hintText: l.clientsSearchHint,
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              counterText: '',
            ),
          ),
        ),
        SizedBox(
          width: 240,
          child: DropdownButtonFormField<AdminUserStatus?>(
            key: ValueKey(status),
            initialValue: status,
            isDense: true,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l.clientsStatusFilter,
              isDense: true,
            ),
            items: [
              DropdownMenuItem(value: null, child: Text(l.clientsStatusAll)),
              for (final s in AdminUserStatus.$valuesDefined)
                DropdownMenuItem(value: s, child: Text(adminStatusLabel(l, s))),
            ],
            onChanged: onStatusChanged,
          ),
        ),
      ],
    );
  }
}

String _name(AdminUser user) => '${user.firstName} ${user.lastName}';

VoidCallback _opens(BuildContext context, AdminUser user) =>
    () => context.go(Routes.adminUser(user.id));

/// A client's current coach, marked when the relationship is paused.
class _Coach extends StatelessWidget {
  const _Coach(this.coach);

  final AdminCurrentCoach? coach;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodyMedium!.muted;
    final coach = this.coach;
    if (coach == null) return Text(l.adminNoCoach, style: style);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${coach.firstName} ${coach.lastName}',
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
        if (coach.relationshipStatus == AdminRelationshipStatus.paused) ...[
          const SizedBox(height: 4),
          AdminRelationshipBadge(coach.relationshipStatus),
        ],
      ],
    );
  }
}

class _UserTable extends StatelessWidget {
  const _UserTable(this.users, {required this.coaches});

  final List<AdminUser> users;

  /// Coach rows end with a client count, client rows with the current coach.
  final bool coaches;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final header = textTheme.labelMedium!.subtle;
    final cell = textTheme.bodyMedium!.muted;
    Widget row(List<Widget> cells, {bool isHeader = false}) => Container(
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: isHeader ? 12 : 10,
      ),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTokens.border)),
      ),
      child: Row(
        spacing: 8,
        children: [
          for (final (i, flex) in const [3, 3, 3, 2, 2, 2].indexed)
            Expanded(flex: flex, child: cells[i]),
        ],
      ),
    );

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          row([
            for (final title in [
              l.clientsColumnName,
              l.emailLabel,
              l.clientsColumnStatus,
              l.adminSignedUp,
              l.adminLastActive,
              coaches ? l.adminClients : l.adminCurrentCoach,
            ])
              Text(title.toUpperCase(), style: header),
          ], isHeader: true),
          for (final user in users)
            InkWell(
              onTap: _opens(context, user),
              child: row([
                Text(
                  _name(user),
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                Text(user.email, overflow: TextOverflow.ellipsis, style: cell),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AdminStatusBadge(user.status),
                ),
                Text(formatAdminDate(context, user.createdAt), style: cell),
                Text(formatAdminDate(context, user.lastActiveAt), style: cell),
                coaches
                    ? Text('${user.clientCount ?? 0}', style: cell)
                    : _Coach(user.currentCoach),
              ]),
            ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard(this.user);

  final AdminUser user;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final detail = textTheme.labelMedium!.subtle;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        onTap: _opens(context, user),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _name(user),
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            Text(
              user.email,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium!.muted,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: AdminStatusBadge(user.status),
            ),
            const SizedBox(height: 8),
            Text(
              '${l.adminSignedUp}: ${formatAdminDate(context, user.createdAt)}',
              style: detail,
            ),
            Text(
              '${l.adminLastActive}: '
              '${formatAdminDate(context, user.lastActiveAt)}',
              style: detail,
            ),
            if (user.role == AdminUserRole.coach)
              Text('${l.adminClients}: ${user.clientCount ?? 0}', style: detail)
            else ...[
              const SizedBox(height: 6),
              Text(l.adminCurrentCoach, style: detail),
              _Coach(user.currentCoach),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = this.body;
    final action = this.action;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Column(
        children: [
          Icon(icon, size: 40, color: AppTokens.textSubtle),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium!.muted,
            ),
          ],
          if (action != null) ...[const SizedBox(height: 20), action],
        ],
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 48),
    child: Center(child: CircularProgressIndicator()),
  );
}
