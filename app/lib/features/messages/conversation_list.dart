import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/generated/export.dart';
import '../../core/avatars.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';
import '../../core/time.dart';
import '../../core/ui/status_badge.dart';
import '../../core/widgets/user_avatar.dart';
import 'chat_format.dart';
import 'messages_repository.dart';
import 'unread_badge.dart';

/// The coach's conversations in the server's order (ended ones last,
/// greyed, with an "Ended" label): avatar or initials, name, the last message
/// on one line ("You: " when it was the coach's), its time and the unread
/// count. A refetch keeps the current rows on screen.
///
/// [where] keeps only some conversations (the client's past ones), shown
/// with [emptyText] when none is left; [showEndedDate] puts "Ended {date}"
/// under an ended row instead of the "Ended" label.
class ConversationList extends ConsumerWidget {
  const ConversationList({
    super.key,
    this.selectedId,
    required this.onSelect,
    this.where,
    this.emptyText,
    this.showEndedDate = false,
  });

  /// The conversation shown beside the list, highlighted.
  final String? selectedId;
  final ValueChanged<Conversation> onSelect;
  final bool Function(Conversation)? where;
  final String? emptyText;
  final bool showEndedDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final value = ref.watch(conversationsProvider);
    final filter = where;
    final all = value.value;
    final conversations = all == null || filter == null
        ? all
        : all.where(filter).toList();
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
    if (conversations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            emptyText ?? l.messagesEmptyCoach,
            textAlign: TextAlign.center,
            style: text.bodyMedium!.muted,
          ),
        ),
      );
    }
    final now = ref.watch(nowProvider)();
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      itemCount: conversations.length,
      itemBuilder: (_, i) {
        final c = conversations[i];
        return _ConversationTile(
          key: ValueKey('conversation-${c.id}'),
          conversation: c,
          selected: c.id == selectedId,
          showEndedDate: showEndedDate,
          now: now,
          onTap: () => onSelect(c),
        );
      },
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    super.key,
    required this.conversation,
    required this.selected,
    required this.showEndedDate,
    required this.now,
    required this.onTap,
  });

  final Conversation conversation;
  final bool selected;
  final bool showEndedDate;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context);
    final c = conversation;
    final ended = c.status == ConversationStatus.ended;
    final other = c.other;
    final last = c.lastMessage;
    final nameColor = ended ? AppTokens.textSubtle : AppTokens.text;
    final endedAt = c.endedAt;
    final endedDate = ended && showEndedDate && endedAt != null
        ? DateFormat.yMMMd(locale.toString()).format(endedAt.toLocal())
        : null;
    final avatar = UserAvatar(
      name: '${other.firstName} ${other.lastName}',
      avatar: other.avatar,
      radius: 20,
      backgroundColor: ended ? AppTokens.surface2 : AppTokens.surface3,
      textColor: nameColor,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: selected ? AppTokens.surface3 : Colors.transparent,
        borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                // An icon has its own colours: fade it to keep the row grey.
                if (ended && avatarAsset(other.avatar) != null)
                  Opacity(opacity: 0.5, child: avatar)
                else
                  avatar,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${other.firstName} ${other.lastName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  (c.unreadCount > 0
                                          ? text.labelLarge
                                          : text.bodyMedium)!
                                      .copyWith(color: nameColor),
                            ),
                          ),
                          if (last != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              _when(last.sentAt, locale),
                              style: text.labelSmall!.subtle,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              last == null
                                  ? ''
                                  : last.mine
                                  ? '${l.messagesYouPrefix}${last.body}'
                                  : last.body,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ended
                                  ? text.bodySmall!.subtle
                                  : text.bodySmall!.muted,
                            ),
                          ),
                          // An ended conversation can still hold unread
                          // messages (they count in the menu badge).
                          if (c.unreadCount > 0) ...[
                            const SizedBox(width: 8),
                            UnreadBadge(c.unreadCount),
                          ],
                          if (ended && endedDate == null) ...[
                            const SizedBox(width: 8),
                            StatusBadge(StatusKind.neutral, l.chatEndedBadge),
                          ],
                        ],
                      ),
                      if (endedDate != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          l.messagesEndedOn(endedDate),
                          style: text.labelSmall!.subtle,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The time for today's messages, else "Yesterday" or the date.
  String _when(DateTime sentAt, Locale locale) =>
      localDay(sentAt) == localDay(now)
      ? timeLabel(sentAt, locale)
      : dayLabel(sentAt, locale, now: now);
}
