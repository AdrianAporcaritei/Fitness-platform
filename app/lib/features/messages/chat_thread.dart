import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../../core/time.dart';
import '../../core/ui/app_snack.dart';
import '../../core/ui/status_badge.dart';
import '../client_profile/server_errors.dart';
import 'chat_composer.dart';
import 'chat_format.dart';
import 'chat_session.dart';
import 'chat_socket.dart';
import 'conversation_avatar.dart';
import 'message_bubble.dart';
import 'messages_repository.dart';

/// One conversation: header (the other person, "Paused"/"Ended"), the
/// messages newest at the bottom with day separators and "Load older", and
/// the composer (replaced by a notice once the conversation has ended).
///
/// While on screen the conversation is in [openThreadsProvider], so live
/// messages are appended here; the other person's unread messages are
/// marked read whenever the thread (re)loads.
class ChatThread extends StatelessWidget {
  const ChatThread({super.key, required this.conversation});

  final Conversation conversation;

  /// Another conversation starts from a fresh view (registration, composer).
  @override
  Widget build(BuildContext context) =>
      _ThreadView(key: ValueKey(conversation.id), conversation: conversation);
}

class _ThreadView extends ConsumerStatefulWidget {
  const _ThreadView({super.key, required this.conversation});

  final Conversation conversation;

  @override
  ConsumerState<_ThreadView> createState() => _ThreadViewState();
}

class _ThreadViewState extends ConsumerState<_ThreadView> {
  late final String _id = widget.conversation.id;
  late final OpenThreads _openThreads;
  final _scroll = ScrollController();
  final _server = ServerErrors();

  /// A send answered CONVERSATION_ENDED: the composer stays, disabled, with
  /// the typed text, under the ended notice.
  bool _endedWhileOpen = false;

  /// The newest unread message of the other person already marked read.
  String? _markedUpTo;

  /// A load found unread messages while the tab was hidden: they are marked
  /// once it is visible again.
  bool _readDeferred = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
    _openThreads = ref.read(openThreadsProvider.notifier);
    // Providers cannot change while the tree builds.
    Future.microtask(() => _openThreads.add(_id));
    ref.listenManual(threadProvider(_id), _onThread, fireImmediately: true);
  }

  @override
  void dispose() {
    final id = _id;
    final openThreads = _openThreads;
    // Riverpod forbids changing providers while the tree is being disposed.
    Future.microtask(() => openThreads.remove(id));
    _lifecycle.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// After every (re)load: marks the other person's unread messages read
  /// (live ones are marked by the chat session, which also waits for a
  /// hidden tab).
  void _onThread(
    AsyncValue<ThreadState>? previous,
    AsyncValue<ThreadState> next,
  ) {
    final loaded = next.value;
    if (loaded == null || next.isLoading) return;
    if (previous != null && !previous.isLoading) return;
    // A reload (after a reconnect) keeps only the newest page: back to the
    // newest message instead of an arbitrary spot in it.
    final before = previous?.value?.messages.length ?? 0;
    if (loaded.messages.length < before) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(0);
      });
    }
    _markRead(loaded);
  }

  void _onLifecycle(AppLifecycleState state) {
    if (!_readDeferred || !_tabVisible()) return;
    _readDeferred = false;
    final loaded = ref.read(threadProvider(_id)).value;
    if (loaded != null) _markRead(loaded);
  }

  /// Marks the other person's unread messages in [loaded] read, at most
  /// once per newest unread message; never while the tab is hidden.
  void _markRead(ThreadState loaded) {
    Message? unread;
    for (final m in loaded.messages.reversed) {
      if (!m.mine && m.readAt == null) {
        unread = m;
        break;
      }
    }
    if (unread == null || unread.id == _markedUpTo) return;
    if (!_tabVisible()) {
      _readDeferred = true;
      return;
    }
    _markedUpTo = unread.id;
    unawaited(
      ref.read(threadProvider(_id).notifier).markRead().catchError((Object _) {
        // Best effort: the next open or reload marks it again.
      }),
    );
  }

  static bool _tabVisible() => switch (WidgetsBinding.instance.lifecycleState) {
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => false,
    _ => true,
  };

  Future<bool> _send(String body) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(_server.clear);
    try {
      await ref.read(threadProvider(_id).notifier).send(body);
      if (_scroll.hasClients && _scroll.offset > 0) {
        unawaited(
          _scroll.animateTo(
            0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          ),
        );
      }
      return true;
    } catch (e) {
      if (!mounted) return false;
      final error = e is ApiError ? e : const ApiError(code: 'UNKNOWN');
      if (error.code == 'CONVERSATION_ENDED') {
        setState(() => _endedWhileOpen = true);
        ref.invalidate(conversationsProvider);
      } else if (error.fieldErrors.any((f) => f.field == 'body')) {
        setState(() => _server.set(l, error, const {'body'}));
      } else {
        showAppSnackOn(
          messenger,
          detailedErrorMessage(l, error),
          kind: SnackKind.error,
        );
      }
      return false;
    }
  }

  Future<void> _loadOlder() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(threadProvider(_id).notifier).loadOlder();
    } catch (e) {
      showAppSnackOn(
        messenger,
        detailedErrorMessage(l, e),
        kind: SnackKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final conversation = widget.conversation;
    final connected =
        ref.watch(chatConnectionProvider) == ChatConnection.connected;
    final endedNotice = Text(
      l.chatEnded,
      textAlign: TextAlign.center,
      style: text.bodyMedium!.muted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(
          conversation: conversation,
          ended:
              _endedWhileOpen ||
              conversation.status == ConversationStatus.ended,
        ),
        const Divider(height: 1),
        if (!connected)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l.chatReconnecting,
              textAlign: TextAlign.center,
              style: text.labelSmall!.muted,
            ),
          ),
        Expanded(child: _messages(context)),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          // One Column in every case, so the composer keeps its text when
          // a send finds the conversation ended.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_endedWhileOpen || !conversation.canSend) endedNotice,
              if (_endedWhileOpen) ...[
                const SizedBox(height: 8),
                _composer(l, enabled: false),
              ] else if (conversation.canSend)
                _composer(l, enabled: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _composer(AppLocalizations l, {required bool enabled}) => ChatComposer(
    key: const ValueKey('composer'),
    enabled: enabled,
    errorText: _server.field(l, 'body'),
    onChanged: () {
      if (_server.field(l, 'body') != null) {
        setState(() => _server.clearField('body'));
      }
    },
    onSend: _send,
  );

  Widget _messages(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final value = ref.watch(threadProvider(_id));
    final state = value.value;
    if (state == null) {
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
                onPressed: () => ref.invalidate(threadProvider(_id)),
                child: Text(l.retry),
              ),
            ],
          ),
        ),
      );
    }
    final messages = state.messages;
    if (messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            l.chatEmptyThread,
            textAlign: TextAlign.center,
            style: text.bodyMedium!.muted,
          ),
        ),
      );
    }
    final locale = Localizations.localeOf(context);
    final now = ref.watch(nowProvider)();
    Message? latestOwn;
    for (final m in messages.reversed) {
      if (m.mine) {
        latestOwn = m;
        break;
      }
    }
    // Newest first: the list is reversed, so it opens at the newest message
    // and stays there as messages arrive while the user is at the bottom.
    final items = <Widget>[];
    for (var i = messages.length - 1; i >= 0; i--) {
      final m = messages[i];
      items.add(
        MessageBubble(
          key: ValueKey(m.id),
          message: m,
          seen: identical(m, latestOwn) && m.readAt != null,
        ),
      );
      if (i == 0 || localDay(messages[i - 1].sentAt) != localDay(m.sentAt)) {
        items.add(_DaySeparator(dayLabel(m.sentAt, locale, now: now)));
      }
    }
    if (state.hasMore) {
      items.add(
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: state.loadingOlder
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : TextButton(
                    onPressed: _loadOlder,
                    child: Text(l.chatLoadOlder),
                  ),
          ),
        ),
      );
    }
    return ListView.builder(
      controller: _scroll,
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: items.length,
      itemBuilder: (_, i) => items[i],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.conversation, required this.ended});

  final Conversation conversation;
  final bool ended;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final other = conversation.other;
    final paused = !ended && conversation.status == ConversationStatus.paused;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          ConversationAvatar(other, ended: ended, radius: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${other.firstName} ${other.lastName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (ended) ...[
            const SizedBox(width: 8),
            StatusBadge(StatusKind.neutral, l.chatEndedBadge),
          ] else if (paused) ...[
            const SizedBox(width: 8),
            StatusBadge(StatusKind.warning, l.chatPaused),
          ],
        ],
      ),
    );
  }
}

class _DaySeparator extends StatelessWidget {
  const _DaySeparator(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall!.muted,
          ),
        ),
        const Expanded(child: Divider()),
      ],
    ),
  );
}
