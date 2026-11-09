import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';

/// Body measurements of one client. Placeholder; built out in the next task.
class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key, required this.clientId});

  final String clientId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(body: Center(child: Text(l.progressTitle)));
  }
}
