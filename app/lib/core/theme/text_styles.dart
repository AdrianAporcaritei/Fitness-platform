import 'package:flutter/material.dart';

import 'tokens.dart';

/// Colour variants of a text role: `textTheme.bodySmall!.muted`.
extension AppTextStyle on TextStyle {
  TextStyle get muted => copyWith(color: AppTokens.textMuted);
  TextStyle get subtle => copyWith(color: AppTokens.textSubtle);
}
