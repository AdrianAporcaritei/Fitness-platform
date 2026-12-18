import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/text_styles.dart';
import 'chat_thread.dart';
import 'messages_repository.dart';

/// The client's messages: the conversation with the current coach (active
/// or paused) opened directly, a "Past conversations" link when ended ones
/// exist, and an empty state without a current coach.
class ClientMessagesPage extends ConsumerWidget {
  const ClientMessagesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final value = ref.watch(conversationsProvider);
    final conversations = value.value;
    if (conversations == null) {
      final error = value.error;
      if (error == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                detailedErrorMessage(l, error),
                textAlign: TextAlign.center,
                style: text.bodyMedium,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref.invalidate(conversationsProvider),
                child: Text(l.retry),
              ),
            ],
          ),
        ),
      );
    }
    final current = conversations
        .where((c) => c.status != ConversationStatus.ended)
        .firstOrNull;
    final hasPast = conversations.any(
      (c) => c.status == ConversationStatus.ended,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasPast)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => context.go(Routes.pastConversations),
                icon: const Icon(Icons.history, size: 18),
                label: Text(l.messagesPastLink),
              ),
            ),
          ),
        Expanded(
          child: current == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l.messagesEmptyClient,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium!.muted,
                    ),
                  ),
                )
              : ChatThread(key: ValueKey(current.id), conversation: current),
        ),
      ],
    );
  }
}
