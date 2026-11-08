import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';

/// Stand-in for the client's workout list and detail until they are built.
class ClientWorkoutsPlaceholder extends StatelessWidget {
  const ClientWorkoutsPlaceholder({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Text(
      AppLocalizations.of(context).clientNavWorkouts,
      style: Theme.of(context).textTheme.headlineSmall,
    ),
  );
}
