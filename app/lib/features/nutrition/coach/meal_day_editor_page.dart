import 'package:flutter/material.dart';

/// Placeholder until the day editor lands (task 8). [dayIndex] is zero-based.
class MealDayEditorPage extends StatelessWidget {
  const MealDayEditorPage({
    super.key,
    required this.id,
    required this.dayIndex,
  });

  final String id;
  final int dayIndex;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
