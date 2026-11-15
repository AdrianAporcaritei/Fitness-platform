import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../coach/workouts/list_page_parts.dart';

/// Opens a picker as a full-height sheet on phones and a dialog-sized one on
/// wide screens. Returns what the picker pops, or null when dismissed.
Future<T?> showPickerSheet<T>(BuildContext context, Widget picker) {
  final wide = MediaQuery.sizeOf(context).width >= listNarrowBreakpoint;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: wide ? const BoxConstraints(maxWidth: 640) : null,
    builder: (_) =>
        FractionallySizedBox(heightFactor: wide ? 0.8 : 1, child: picker),
  );
}

/// The layout shared by the picker sheets: title with a close button, a
/// debounced search field, an optional [filter] and a scrolling list of
/// [children].
class PickerSheetScaffold extends StatefulWidget {
  const PickerSheetScaffold({
    super.key,
    required this.title,
    required this.searchHint,
    required this.onSearch,
    required this.children,
    this.filter,
  });

  final String title;
  final String searchHint;

  /// Called with the search text 300 ms after the last keystroke.
  final ValueChanged<String> onSearch;
  final Widget? filter;
  final List<Widget> children;

  @override
  State<PickerSheetScaffold> createState() => _PickerSheetScaffoldState();
}

class _PickerSheetScaffoldState extends State<PickerSheetScaffold> {
  static const _searchDelay = Duration(milliseconds: 300);

  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_searchDelay, () {
      if (mounted) widget.onSearch(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: l.cancel,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: ListSearchField(
            controller: _search,
            onChanged: _onSearchChanged,
            hint: widget.searchHint,
          ),
        ),
        if (widget.filter != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: widget.filter,
          ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: widget.children,
          ),
        ),
      ],
    );
  }
}
