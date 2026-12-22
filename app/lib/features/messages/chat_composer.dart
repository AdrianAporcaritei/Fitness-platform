import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';

/// Server limit of a message body, in Unicode code points.
const maxMessageLength = 2000;

/// The counter shows from this many code points on.
const messageCounterFrom = 1800;

/// The message field and Send button. Enter sends and Shift+Enter adds a
/// line (hardware keyboards, e.g. on the web); Send is disabled while the
/// text is blank or over the limit. The text is cleared only after [onSend]
/// reports success, so a failed send keeps it.
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.onSend,
    this.enabled = true,
    this.errorText,
    this.onChanged,
  });

  /// Sends the trimmed text; true when it was sent.
  final Future<bool> Function(String body) onSend;

  /// False keeps the typed text but blocks editing and sending.
  final bool enabled;

  /// A server error about the text, shown under the field.
  final String? errorText;
  final VoidCallback? onChanged;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _controller = TextEditingController();
  late final _focus = FocusNode(onKeyEvent: _onKey);
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _body => _controller.text.trim();

  bool get _canSend =>
      widget.enabled &&
      !_busy &&
      _body.isNotEmpty &&
      _body.runes.length <= maxMessageLength;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        (event.logicalKey != LogicalKeyboardKey.enter &&
            event.logicalKey != LogicalKeyboardKey.numpadEnter)) {
      return KeyEventResult.ignored;
    }
    // Shift+Enter: the platform adds the new line.
    if (HardwareKeyboard.instance.isShiftPressed) return KeyEventResult.ignored;
    // An input method is still composing (e.g. accents): Enter confirms it.
    if (_controller.value.composing.isValid) return KeyEventResult.ignored;
    _send();
    return KeyEventResult.handled;
  }

  Future<void> _send() async {
    if (!_canSend) return;
    setState(() => _busy = true);
    final sent = await widget.onSend(_body);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (sent) _controller.clear();
    });
    if (sent) _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final length = _controller.text.runes.length;
    final over = length > maxMessageLength;
    final error = widget.errorText;
    final showCounter = length >= messageCounterFrom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                enabled: widget.enabled,
                minLines: 1,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                onChanged: (_) {
                  setState(() {});
                  widget.onChanged?.call();
                },
                decoration: InputDecoration(hintText: l.chatComposerHint),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: l.chatSend,
              onPressed: _canSend ? _send : null,
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
            ),
          ],
        ),
        if (error != null || showCounter)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 12, right: 56),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: error == null
                      ? const SizedBox.shrink()
                      : Text(
                          error,
                          style: text.bodySmall!.copyWith(
                            color: AppTokens.errorText,
                          ),
                        ),
                ),
                if (showCounter)
                  Text(
                    '$length/$maxMessageLength',
                    style: over
                        ? text.labelSmall!.copyWith(color: AppTokens.errorText)
                        : text.labelSmall!.muted,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
