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
import '../coach/shell/coach_shell.dart';
import 'chat_thread.dart';
import 'conversation_list.dart';
import 'messages_repository.dart';

/// The coach's messages. Wide (the shell's sidebar breakpoint): the list
/// beside the thread of [conversationId] (or a hint). Narrow: the list, or
/// the thread alone when [conversationId] is given (back returns to the
/// list).
class CoachMessagesPage extends StatelessWidget {
  const CoachMessagesPage({super.key, this.conversationId});

  final String? conversationId;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= coachSidebarBreakpoint;
    final id = conversationId;
    if (!wide) {
      if (id != null) return CoachMessageThreadPage(conversationId: id);
      return _ListPane(
        selectedId: null,
        onSelect: (c) => context.go(Routes.coachMessage(c.id)),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 320,
          child: _ListPane(
            selectedId: id,
            onSelect: (c) => context.go(Routes.coachMessagesSelected(c.id)),
          ),
        ),
        const VerticalDivider(width: 1, color: AppTokens.border),
        Expanded(
          child: id == null
              ? const _SelectHint()
              : _ThreadPane(conversationId: id),
        ),
      ],
    );
  }
}

/// One conversation on a narrow screen: a back button to the list above
/// the thread.
class CoachMessageThreadPage extends StatelessWidget {
  const CoachMessageThreadPage({super.key, required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
        child: Align(
          alignment: Alignment.centerLeft,
          child: BackButton(
            color: AppTokens.textMuted,
            onPressed: () => context.go(Routes.coachMessages),
          ),
        ),
      ),
      Expanded(child: _ThreadPane(conversationId: conversationId)),
    ],
  );
}

class _ListPane extends StatelessWidget {
  const _ListPane({required this.selectedId, required this.onSelect});

  final String? selectedId;
  final ValueChanged<Conversation> onSelect;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Text(
            l.messagesTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        Expanded(
          child: ConversationList(selectedId: selectedId, onSelect: onSelect),
        ),
      ],
    );
  }
}

/// The thread of [conversationId], found in the conversation list (a
/// refetch keeps the thread mounted). A conversation that leaves the list
/// while shown (ended without messages from the client) stays shown as last
/// listed, so a send that found it ended keeps the notice and the typed
/// text.
class _ThreadPane extends ConsumerStatefulWidget {
  const _ThreadPane({required this.conversationId});

  final String conversationId;

  @override
  ConsumerState<_ThreadPane> createState() => _ThreadPaneState();
}

class _ThreadPaneState extends ConsumerState<_ThreadPane> {
  /// The conversation shown, as last listed.
  Conversation? _shown;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(conversationsProvider);
    final conversations = value.value;
    if (conversations == null) {
      if (value.hasError) return _Notice(detailedErrorMessage(l, value.error!));
      return const Center(child: CircularProgressIndicator());
    }
    final id = widget.conversationId;
    final shown = _shown;
    final conversation =
        conversations.where((c) => c.id == id).firstOrNull ??
        (shown?.id == id ? shown : null);
    _shown = conversation;
    if (conversation == null) {
      return _Notice(
        errorMessage(l, const ApiError(code: 'CONVERSATION_NOT_FOUND')),
      );
    }
    return ChatThread(
      key: ValueKey(conversation.id),
      conversation: conversation,
    );
  }
}

class _SelectHint extends StatelessWidget {
  const _SelectHint();

  @override
  Widget build(BuildContext context) =>
      _Notice(AppLocalizations.of(context).messagesSelectHint);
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
