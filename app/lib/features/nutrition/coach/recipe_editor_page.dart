import 'package:flutter/material.dart';

/// The recipe editor; [id] is null for a new recipe. A placeholder until the
/// editor task fills it in.
class RecipeEditorPage extends StatelessWidget {
  const RecipeEditorPage({super.key, this.id});

  final String? id;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
