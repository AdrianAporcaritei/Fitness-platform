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
import 'unread_badge.dart';

/// The client's messages: the conversation with the current coach (active
/// or paused) opened directly, a "Past conversations" link (with the ended
/// conversations' unread count) when ended ones exist, and an empty state
/// without a current coach.
///
/// The conversation opened in this visit stays shown when it ends meanwhile
/// (a send finding it ended keeps the notice and the disabled composer with
/// the typed text), even if it leaves the list.
class ClientMessagesPage extends ConsumerStatefulWidget {
  const ClientMessagesPage({super.key});

  @override
  ConsumerState<ClientMessagesPage> createState() => _ClientMessagesPageState();
}

class _ClientMessagesPageState extends ConsumerState<ClientMessagesPage> {
  /// The conversation shown in this visit, as last listed.
  Conversation? _shown;

  @override
  Widget build(BuildContext context) {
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
    final shown = _shown;
    final current = shown == null
        ? conversations
              .where((c) => c.status != ConversationStatus.ended)
              .firstOrNull
        : conversations.where((c) => c.id == shown.id).firstOrNull ?? shown;
    _shown = current;
    final past = conversations.where(
      (c) => c.status == ConversationStatus.ended,
    );
    final hasPast = past.isNotEmpty;
    final pastUnread = past.fold(0, (sum, c) => sum + c.unreadCount);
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
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.messagesPastLink),
                    if (pastUnread > 0) ...[
                      const SizedBox(width: 6),
                      UnreadBadge(pastUnread),
                    ],
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          key: const ValueKey('thread-area'),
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
