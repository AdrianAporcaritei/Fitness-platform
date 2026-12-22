import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';
import 'chat_format.dart';

/// One message: the caller's own on the right in the accent colour, the other
/// person's on the left; the time under it, plus "Seen" when [seen].
class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message, this.seen = false});

  final Message message;

  /// Shown under the caller's latest message once the other person read it.
  final bool seen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final mine = message.mine;
    final meta = text.labelSmall!.subtle;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          crossAxisAlignment: mine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: min(560, constraints.maxWidth * 0.8),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: mine ? AppTokens.accent : AppTokens.surface2,
                  border: mine ? null : Border.all(color: AppTokens.border),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(AppTokens.radius),
                    topRight: const Radius.circular(AppTokens.radius),
                    bottomLeft: Radius.circular(
                      mine ? AppTokens.radius : AppTokens.radiusSmall / 2,
                    ),
                    bottomRight: Radius.circular(
                      mine ? AppTokens.radiusSmall / 2 : AppTokens.radius,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Text(
                    message.body,
                    style: text.bodyMedium!.copyWith(
                      color: mine ? AppTokens.onAccent : AppTokens.text,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  timeLabel(message.sentAt, Localizations.localeOf(context)),
                  style: meta,
                ),
                if (seen) ...[
                  Text(' · ', style: meta),
                  Text(l.chatSeen, style: meta),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
