import 'package:flutter/material.dart';

import '../avatars.dart';
import '../theme/tokens.dart';

/// A person's circle: the chosen icon, else the initials of [name]. Always
/// shown beside the name, so screen readers skip it.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.avatar,
    this.radius = 18,
    this.backgroundColor,
    this.textColor,
  });

  final String name;

  /// Key of a built-in avatar.
  final String? avatar;
  final double radius;

  /// Behind the initials and while the icon loads.
  final Color? backgroundColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final asset = avatarAsset(avatar);
    // Decoded at the size it is drawn: scaling the large source while drawing
    // blurs the details of a small icon.
    final pixels = (radius * 2 * MediaQuery.devicePixelRatioOf(context)).ceil();
    final text = Theme.of(context).textTheme;
    final style = radius < 18 ? text.labelMedium : text.labelLarge;
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: radius,
        backgroundColor: backgroundColor ?? AppTokens.surface3,
        backgroundImage: asset == null
            ? null
            : ResizeImage(AssetImage(asset), width: pixels),
        child: asset == null
            ? Text(_initials, style: style?.copyWith(color: textColor))
            : null,
      ),
    );
  }

  /// The first letters of the first and the last word of [name].
  String get _initials {
    final words = name
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    return [
      if (words.isNotEmpty) words.first,
      if (words.length > 1) words.last,
    ].map((w) => w.characters.first.toUpperCase()).join();
  }
}
