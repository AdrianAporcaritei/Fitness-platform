import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';

/// Below this width the list pages use phone gutters and rows stack.
const listNarrowBreakpoint = 600.0;

/// State logic shared by the workout library and the plan list: the debounced
/// search field, row actions followed by a reload, and the redirect from an
/// empty page past the last one. The page supplies how its query is shown in
/// the URL and how its list reloads.
mixin ListPageLogic<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  static const _searchDelay = Duration(milliseconds: 300);

  /// The search text currently in the URL.
  String get querySearch;

  /// Shows the first page of a new [search] in the URL.
  void showSearch(String search);

  /// Shows [page] (zero-based) of the current query in the URL.
  void showPage(int page);

  /// Refreshes the list (`ref.invalidate` of its provider).
  void reloadList();

  late final search = TextEditingController(text: querySearch);
  Timer? _debounce;
  bool busy = false;

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The URL changed from outside the field (clear search, back button).
    if (querySearch != search.text && _debounce?.isActive != true) {
      search.text = querySearch;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    search.dispose();
    super.dispose();
  }

  void onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_searchDelay, () {
      if (mounted) showSearch(value);
    });
  }

  void clearSearch() {
    _debounce?.cancel();
    search.clear();
    showSearch('');
  }

  /// An empty page after the last one.
  bool isPastEnd({
    required int itemCount,
    required int page,
    required int totalPages,
  }) => itemCount == 0 && page > 0 && page >= totalPages;

  /// Moves to the last page once the frame is built.
  void showLastPageAfterFrame(int totalPages) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showPage(max(0, totalPages - 1));
    });
  }

  /// Runs a row action, reports a failure, then reloads the list (also after
  /// a failure: the item may have changed meanwhile).
  Future<void> runAction(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
    } on ApiError catch (e) {
      if (mounted) snack(errorMessage(AppLocalizations.of(context), e));
    } catch (_) {
      if (mounted) {
        snack(
          errorMessage(
            AppLocalizations.of(context),
            const ApiError(code: 'UNKNOWN'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
        reloadList();
      }
    }
  }

  void snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// The search box above a list.
class ListSearchField extends StatelessWidget {
  const ListSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.hint,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        maxLength: 100,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search, size: 20),
          isDense: true,
          counterText: '',
        ),
      ),
    ),
  );
}

/// "1-20 of 45" with previous and next buttons; [page] is zero-based.
class ListPagination extends StatelessWidget {
  const ListPagination({
    super.key,
    required this.page,
    required this.size,
    required this.itemCount,
    required this.totalItems,
    required this.totalPages,
    required this.onPage,
  });

  final int page;
  final int size;
  final int itemCount;
  final int totalItems;
  final int totalPages;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final first = page * size + 1;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          l.clientsRange(first, first + itemCount - 1, totalItems),
          style: const TextStyle(color: AppTokens.textSubtle),
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: l.previousPage,
          onPressed: page > 0 ? () => onPage(page - 1) : null,
          icon: const Icon(Icons.chevron_left),
        ),
        IconButton(
          tooltip: l.nextPage,
          onPressed: page + 1 < totalPages ? () => onPage(page + 1) : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

/// An icon, a title, optional text and one action in a bordered box: empty
/// states, no matches, load errors.
class ListMessage extends StatelessWidget {
  const ListMessage({
    super.key,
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
    final body = this.body;
    final action = this.action;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        border: Border.all(color: AppTokens.border),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: AppTokens.textSubtle),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTokens.textMuted),
            ),
          ],
          if (action != null) ...[const SizedBox(height: 20), action],
        ],
      ),
    );
  }
}

class ListCentered extends StatelessWidget {
  const ListCentered({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48),
    child: Center(child: child),
  );
}
