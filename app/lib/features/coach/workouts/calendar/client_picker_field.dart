import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../clients/clients_repository.dart';

/// A client the coach picked.
typedef ClientChoice = ({String id, String name, ClientListStatus status});

/// A search box over the coach's clients (server-side, debounced). Only ACTIVE
/// and PAUSED clients are offered. With [allLabel] the list starts with an
/// entry that clears the choice (calls [onChanged] with null).
class ClientPickerField extends ConsumerStatefulWidget {
  const ClientPickerField({
    super.key,
    required this.selectedId,
    required this.activeOnly,
    required this.onChanged,
    this.selectedName,
    this.allLabel,
    this.label,
    this.fieldKey,
  });

  final String? selectedId;

  /// Name to show for [selectedId] before the coach has picked one here.
  final String? selectedName;

  /// Ask the server for ACTIVE clients only (booking); the filter also lists
  /// paused ones.
  final bool activeOnly;
  final ValueChanged<ClientChoice?> onChanged;
  final String? allLabel;
  final String? label;

  /// Key of the text box, for tests.
  final Key? fieldKey;

  @override
  ConsumerState<ClientPickerField> createState() => _ClientPickerFieldState();
}

class _ClientPickerFieldState extends ConsumerState<ClientPickerField> {
  static const _searchDelay = Duration(milliseconds: 300);
  static const _all = (id: '', name: '', status: ClientListStatus.active);

  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;
  ClientChoice? _picked;

  String? get _shownName {
    final id = widget.selectedId;
    if (id == null) return null;
    return _picked?.id == id ? _picked!.name : widget.selectedName;
  }

  @override
  void initState() {
    super.initState();
    _syncText();
    _focus.addListener(() {
      // Leaving the box without choosing puts the current choice back.
      if (!_focus.hasFocus) _syncText();
    });
  }

  @override
  void didUpdateWidget(ClientPickerField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus) {
      // Not while building: changing the text notifies the autocomplete.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_focus.hasFocus) _syncText();
      });
    }
  }

  void _syncText() {
    final name = _shownName ?? '';
    if (_controller.text != name) _controller.text = name;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<Iterable<ClientChoice>> _options(TextEditingValue value) {
    _debounce?.cancel();
    final text = value.text;
    // The shown name is not a search.
    final isSearch = text.trim().isNotEmpty && text != _shownName;
    final done = Completer<Iterable<ClientChoice>>();
    Future<void> run() async {
      try {
        final page = await ref
            .read(clientsRepositoryProvider)
            .search(
              isSearch ? text : '',
              status: widget.activeOnly ? ClientListStatus.active : null,
            );
        done.complete([
          if (widget.allLabel != null) _all,
          for (final c in page.items)
            if (c.status == ClientListStatus.active ||
                (!widget.activeOnly && c.status == ClientListStatus.paused))
              (id: c.id, name: c.name ?? '', status: c.status),
        ]);
      } on ApiError {
        done.complete(const []);
      }
    }

    if (isSearch) {
      _debounce = Timer(_searchDelay, run);
    } else {
      run();
    }
    return done.future;
  }

  void _select(ClientChoice c) {
    if (c.id.isEmpty) {
      _picked = null;
      _controller.clear();
      widget.onChanged(null);
    } else {
      _picked = c;
      widget.onChanged(c);
    }
    _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final selected = widget.selectedId != null;
    return RawAutocomplete<ClientChoice>(
      textEditingController: _controller,
      focusNode: _focus,
      optionsBuilder: _options,
      displayStringForOption: (c) => c.name,
      onSelected: _select,
      fieldViewBuilder: (context, controller, focusNode, onSubmit) => TextField(
        key: widget.fieldKey,
        controller: controller,
        focusNode: focusNode,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: selected ? null : widget.allLabel ?? l.bookClient,
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: selected && widget.allLabel == null
              ? IconButton(
                  tooltip: MaterialLocalizations.of(context)
                      .deleteButtonTooltip,
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    _picked = null;
                    controller.clear();
                    widget.onChanged(null);
                  },
                )
              : null,
        ),
      ),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(AppTokens.radius),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240, maxWidth: 320),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final c in options)
                  ListTile(
                    dense: true,
                    title: Text(c.id.isEmpty ? widget.allLabel! : c.name),
                    trailing: c.status == ClientListStatus.paused
                        ? Text(
                            l.calendarPaused,
                            style: const TextStyle(color: AppTokens.textMuted),
                          )
                        : null,
                    onTap: () => onSelected(c),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
