import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';

/// The day's note. With [onSave] it is a text field (up to 1000 characters)
/// that saves when it loses focus and its trimmed text differs from [notes]
/// (blank saves null); without it the note is read-only and hidden when
/// empty.
class DiaryNoteField extends StatefulWidget {
  const DiaryNoteField({super.key, required this.notes, this.onSave});

  final String? notes;
  final ValueChanged<String?>? onSave;

  @override
  State<DiaryNoteField> createState() => _DiaryNoteFieldState();
}

class _DiaryNoteFieldState extends State<DiaryNoteField> {
  late final _controller = TextEditingController(text: widget.notes ?? '');
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(DiaryNoteField old) {
    super.didUpdateWidget(old);
    // A saved or reloaded note replaces the text unless it is being typed.
    if (old.notes != widget.notes && !_focus.hasFocus) {
      _controller.text = widget.notes ?? '';
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focus.hasFocus) return;
    final text = _controller.text.trim();
    if (text == (widget.notes ?? '')) return;
    widget.onSave?.call(text.isEmpty ? null : text);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (widget.onSave == null) {
      final notes = widget.notes?.trim() ?? '';
      if (notes.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.diaryNote,
            style: const TextStyle(
              color: AppTokens.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(notes),
        ],
      );
    }
    return TextField(
      key: const Key('diary-note'),
      controller: _controller,
      focusNode: _focus,
      maxLength: 1000,
      minLines: 2,
      maxLines: 6,
      decoration: InputDecoration(labelText: l.diaryNote),
    );
  }
}
