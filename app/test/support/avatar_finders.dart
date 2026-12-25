import 'package:ana_fit_lab/core/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The circles showing the built-in icon [key].
Finder avatarImage(String key) => find.byWidgetPredicate((w) {
  final shown = w is CircleAvatar ? w.backgroundImage : null;
  final image = shown is ResizeImage ? shown.imageProvider : shown;
  return image is AssetImage && image.assetName == 'assets/avatars/$key.webp';
});

/// The avatar drawn for the person called [name].
Finder avatarOf(String name) =>
    find.byWidgetPredicate((w) => w is UserAvatar && w.name == name);

/// [initials] inside the avatar of [name].
Finder initialsOf(String name, String initials) =>
    find.descendant(of: avatarOf(name), matching: find.text(initials));
