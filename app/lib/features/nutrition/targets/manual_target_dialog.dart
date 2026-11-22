import 'package:flutter/widgets.dart';

/// Opens the hand-typed target dialog for [clientId]; true when a target was
/// saved. The dialog itself arrives with the next task.
Future<bool> showManualTargetDialog(BuildContext context, String clientId) =>
    Future.value(false);
