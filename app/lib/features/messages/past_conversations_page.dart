import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';
import 'chat_thread.dart';
import 'conversation_list.dart';
import 'messages_repository.dart';

/// The client's ended conversations, each with the day it ended; a tap
/// opens it read-only.
class PastConversationsPage extends StatelessWidget {
  const PastConversationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BackRow(to: Routes.messages, title: l.messagesPastLink),
        Expanded(
          child: ConversationList(
            where: (c) => c.status == ConversationStatus.ended,
            emptyText: l.messagesEmptyCoach,
            showEndedDate: true,
            onSelect: (c) => context.go(Routes.message(c.id)),
          ),
        ),
      ],
    );
  }
}

/// One of the client's conversations (found in the conversation list),
/// with a back button to the past conversations. An ended one has no
/// composer.
class ClientMessageThreadPage extends ConsumerWidget {
  const ClientMessageThreadPage({super.key, required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(conversationsProvider);
    final conversations = value.value;
    final Widget body;
    if (conversations == null) {
      body = value.hasError
          ? _Notice(detailedErrorMessage(l, value.error!))
          : const Center(child: CircularProgressIndicator());
    } else {
      final conversation = conversations
          .where((c) => c.id == conversationId)
          .firstOrNull;
      body = conversation == null
          ? _Notice(
              errorMessage(l, const ApiError(code: 'CONVERSATION_NOT_FOUND')),
            )
          : ChatThread(
              key: ValueKey(conversation.id),
              conversation: conversation,
            );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _BackRow(to: Routes.pastConversations),
        Expanded(child: body),
      ],
    );
  }
}

class _BackRow extends StatelessWidget {
  const _BackRow({required this.to, this.title});

  final String to;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
      child: Row(
        children: [
          BackButton(
            color: AppTokens.textMuted,
            onPressed: () => context.go(to),
          ),
          if (title != null) ...[
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium!.muted,
      ),
    ),
  );
}
