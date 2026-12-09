import 'package:flutter/material.dart';

import '../../coach/workouts/library/draft_text_field.dart';

/// The amount of a food: a number field (decimal comma accepted) and, when
/// the food has a portion, a `g | <portion>` toggle. Switching the unit does
/// not touch the text.
class FoodAmountInput extends StatelessWidget {
  const FoodAmountInput({
    super.key,
    required this.amountText,
    required this.inPortions,
    required this.onAmountChanged,
    required this.onUnitChanged,
    this.portionName,
    this.portionG,
    this.errorText,
    this.enabled = true,
  });

  final String amountText;

  /// True: the amount counts the food's portions.
  final bool inPortions;
  final String? portionName;
  final double? portionG;
  final ValueChanged<String> onAmountChanged;
  final ValueChanged<bool> onUnitChanged;

  /// Marks the field as invalid. A non-empty text is shown under it; an
  /// empty one only marks the field (the caller shows the message).
  final String? errorText;
  final bool enabled;

  bool get _hasPortion => portionName != null && portionG != null;

  @override
  Widget build(BuildContext context) {
    final error = errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 112,
              child: DraftTextField(
                value: amountText,
                onChanged: onAmountChanged,
                enabled: enabled,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  // The message is shown under the field; this marks it.
                  error: error == null ? null : const SizedBox.shrink(),
                ),
              ),
            ),
            if (_hasPortion)
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  const ButtonSegment(value: false, label: Text('g')),
                  ButtonSegment(
                    value: true,
                    label: Text(
                      portionName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                selected: {inPortions},
                onSelectionChanged: enabled
                    ? (s) => onUnitChanged(s.single)
                    : null,
              ),
          ],
        ),
        if (error != null && error.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}
