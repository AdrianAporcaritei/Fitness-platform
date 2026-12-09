import 'package:ana_fit_lab/core/theme/contrast.dart';
import 'package:ana_fit_lab/core/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('contrastRatioMatchesWcagReferences', () {
    const black = Color(0xFF000000);
    const white = Color(0xFFFFFFFF);
    expect(contrastRatio(black, white), closeTo(21.0, 0.01));
    expect(contrastRatio(AppTokens.accent, AppTokens.accent), 1.0);
    expect(contrastRatio(const Color(0xFF777777), white), closeTo(4.48, 0.01));
    expect(
      contrastRatio(white, const Color(0xFF777777)),
      contrastRatio(const Color(0xFF777777), white),
    );
  });

  test('textColoursPassAaOnEveryBackground', () {
    const texts = {
      'text': AppTokens.text,
      'textMuted': AppTokens.textMuted,
      'textSubtle': AppTokens.textSubtle,
      'accent': AppTokens.accent,
      'errorText': AppTokens.errorText,
      'success': AppTokens.success,
      'warning': AppTokens.warning,
      'info': AppTokens.info,
    };
    const backgrounds = {
      'background': AppTokens.background,
      'surface': AppTokens.surface,
      'surface2': AppTokens.surface2,
      'surface3': AppTokens.surface3,
    };
    for (final t in texts.entries) {
      for (final b in backgrounds.entries) {
        expect(
          contrastRatio(t.value, b.value),
          greaterThanOrEqualTo(4.5),
          reason: '${t.key} on ${b.key}',
        );
      }
    }
  });

  test('statusColoursPassOnTheirSurfaces', () {
    final pairs = {
      'success/successSurface': (AppTokens.success, AppTokens.successSurface),
      'warning/warningSurface': (AppTokens.warning, AppTokens.warningSurface),
      'info/infoSurface': (AppTokens.info, AppTokens.infoSurface),
      'errorText/errorSurface': (AppTokens.errorText, AppTokens.errorSurface),
      'accent/accentSurface': (AppTokens.accent, AppTokens.accentSurface),
      'onAccent/accent': (AppTokens.onAccent, AppTokens.accent),
    };
    for (final p in pairs.entries) {
      expect(
        contrastRatio(p.value.$1, p.value.$2),
        greaterThanOrEqualTo(4.5),
        reason: p.key,
      );
    }
  });

  test('newTokensHaveSpecValues', () {
    expect(AppTokens.successBorder, const Color(0xFF2B5A3A));
    expect(AppTokens.warning, const Color(0xFFF5C04A));
    expect(AppTokens.warningSurface, const Color(0xFF2A2210));
    expect(AppTokens.warningBorder, const Color(0xFF5A4614));
    expect(AppTokens.info, const Color(0xFF7AB8F5));
    expect(AppTokens.infoSurface, const Color(0xFF10202E));
    expect(AppTokens.infoBorder, const Color(0xFF1F3D5C));
  });
}
