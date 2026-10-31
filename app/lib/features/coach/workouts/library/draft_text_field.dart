import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A text field that shows [value] from the editor draft and reports edits
/// through [onChanged]. Owns its controller and follows [value] when the draft
/// changes from outside (a row removed, a set added, a save reloaded).
class DraftTextField extends StatefulWidget {
  const DraftTextField({
    super.key,
    required this.value,
    required this.onChanged,
    this.decoration = const InputDecoration(),
    this.keyboardType,
    this.inputFormatters,
    this.minLines,
    this.maxLines = 1,
    this.textAlign = TextAlign.start,
    this.style,
    this.enabled = true,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final InputDecoration decoration;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? minLines;
  final int? maxLines;
  final TextAlign textAlign;
  final TextStyle? style;

  /// False shows the value without letting it change.
  final bool enabled;

  @override
  State<DraftTextField> createState() => _DraftTextFieldState();
}

class _DraftTextFieldState extends State<DraftTextField> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(DraftTextField old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    onChanged: widget.onChanged,
    decoration: widget.decoration,
    keyboardType: widget.keyboardType,
    inputFormatters: widget.inputFormatters,
    minLines: widget.minLines,
    maxLines: widget.maxLines,
    textAlign: widget.textAlign,
    style: widget.style,
    enabled: widget.enabled,
  );
}
