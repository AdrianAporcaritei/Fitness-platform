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

  /// Saves the note; resolves to false when the save failed, so a later blur
  /// or dispose tries again.
  final Future<bool> Function(String? notes)? onSave;

  @override
  State<DiaryNoteField> createState() => _DiaryNoteFieldState();
}

class _DiaryNoteFieldState extends State<DiaryNoteField> {
  late final _controller = TextEditingController(text: widget.notes ?? '');
  final _focus = FocusNode();

  /// The text last saved or loaded; saving again waits for a change.
  late String _saved = widget.notes ?? '';

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(DiaryNoteField old) {
    super.didUpdateWidget(old);
    // A saved or reloaded note replaces the text unless it is being typed.
    if (old.notes != widget.notes) {
      _saved = widget.notes ?? '';
      if (!_focus.hasFocus) _controller.text = _saved;
    }
  }

  @override
  void dispose() {
    // Leaving without a blur (another day picked) must not lose the text.
    _saveIfChanged();
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focus.hasFocus) _saveIfChanged();
  }

  void _saveIfChanged() {
    final onSave = widget.onSave;
    final text = _controller.text.trim();
    if (onSave == null || text == _saved) return;
    final previous = _saved;
    _saved = text;
    onSave(text.isEmpty ? null : text).then((ok) {
      if (!ok && _saved == text) _saved = previous;
    });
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
