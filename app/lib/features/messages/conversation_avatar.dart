import 'package:flutter/material.dart';

import '../../core/api/generated/export.dart';
import '../../core/avatars.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/user_avatar.dart';

/// The other person of a conversation, greyed once it has [ended].
class ConversationAvatar extends StatelessWidget {
  const ConversationAvatar(
    this.person, {
    super.key,
    required this.ended,
    this.radius = 20,
  });

  final Author person;
  final bool ended;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final avatar = UserAvatar(
      name: '${person.firstName} ${person.lastName}',
      avatar: person.avatar,
      radius: radius,
      backgroundColor: ended ? AppTokens.surface2 : AppTokens.surface3,
      textColor: ended ? AppTokens.textSubtle : AppTokens.text,
    );
    // An icon has its own colours: fade it to look greyed too.
    return ended && avatarAsset(person.avatar) != null
        ? Opacity(opacity: 0.5, child: avatar)
        : avatar;
  }
}
