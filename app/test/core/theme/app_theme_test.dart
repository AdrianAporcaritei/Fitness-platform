import 'package:ana_fit_lab/core/theme/app_theme.dart';
import 'package:ana_fit_lab/core/theme/contrast.dart';
import 'package:ana_fit_lab/core/theme/text_styles.dart';
import 'package:ana_fit_lab/core/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('buildAppTheme is a dark Poppins theme using the design tokens', () {
    final theme = buildAppTheme();

    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, const Color(0xFF0E0E0F));
    expect(theme.colorScheme.primary, const Color(0xFFFB923C));
    expect(theme.colorScheme.onPrimary, const Color(0xFF1F0D02));
    expect(theme.colorScheme.error, const Color(0xFFFF8A80));
    expect(theme.textTheme.bodyMedium!.fontFamily, 'Poppins');
  });

  test('FilledButton minimum size is finite (works inside a Row)', () {
    final style = buildAppTheme().filledButtonTheme.style!;
    expect(style.minimumSize!.resolve({}), const Size(64, 48));
  });

  test('textRolesFollowTheScale', () {
    final t = buildAppTheme().textTheme;
    final roles = <String, (TextStyle?, double, FontWeight)>{
      'displaySmall': (t.displaySmall, 28, FontWeight.w600),
      'headlineSmall': (t.headlineSmall, 24, FontWeight.w600),
      'titleLarge': (t.titleLarge, 20, FontWeight.w600),
      'titleMedium': (t.titleMedium, 16, FontWeight.w600),
      'titleSmall': (t.titleSmall, 14, FontWeight.w600),
      'bodyLarge': (t.bodyLarge, 16, FontWeight.w400),
      'bodyMedium': (t.bodyMedium, 14, FontWeight.w400),
      'bodySmall': (t.bodySmall, 13, FontWeight.w400),
      'labelLarge': (t.labelLarge, 14, FontWeight.w600),
      'labelMedium': (t.labelMedium, 12, FontWeight.w500),
      'labelSmall': (t.labelSmall, 11, FontWeight.w500),
    };
    roles.forEach((name, r) {
      expect(r.$1!.fontSize, r.$2, reason: '$name size');
      expect(r.$1!.fontWeight, r.$3, reason: '$name weight');
      expect(r.$1!.fontFamily, 'Poppins', reason: '$name family');
      expect(r.$1!.color, AppTokens.text, reason: '$name colour');
    });
  });

  test('mutedAndSubtleOnlyChangeColour', () {
    final base = buildAppTheme().textTheme.bodySmall!;
    expect(base.muted.color, AppTokens.textMuted);
    expect(base.subtle.color, AppTokens.textSubtle);
    for (final s in [base.muted, base.subtle]) {
      expect(s.fontSize, base.fontSize);
      expect(s.fontWeight, base.fontWeight);
      expect(s.fontFamily, base.fontFamily);
    }
  });

  test('componentThemesUseTokens', () {
    final t = buildAppTheme();
    expect(t.cardTheme.color, AppTokens.surface);
    expect(t.cardTheme.elevation, 0);
    expect(t.cardTheme.margin, EdgeInsets.zero);
    final cardShape = t.cardTheme.shape! as RoundedRectangleBorder;
    expect(cardShape.side.color, AppTokens.border);
    expect(cardShape.borderRadius, BorderRadius.circular(12));

    expect(t.dialogTheme.backgroundColor, AppTokens.surface2);
    expect(
      (t.dialogTheme.shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(16),
    );
    expect(t.bottomSheetTheme.backgroundColor, AppTokens.surface2);
    expect(t.bottomSheetTheme.showDragHandle, isTrue);
    expect(t.snackBarTheme.behavior, SnackBarBehavior.floating);
    expect(t.snackBarTheme.backgroundColor, AppTokens.surface3);

    final outlined = t.outlinedButtonTheme.style!;
    expect(outlined.side!.resolve({})!.color, AppTokens.borderStrong);
    expect(outlined.foregroundColor!.resolve({}), AppTokens.text);
    expect(outlined.minimumSize!.resolve({})!.height, 48);

    final cb = t.checkboxTheme;
    expect(cb.fillColor!.resolve({WidgetState.selected}), AppTokens.accent);
    expect(cb.checkColor!.resolve({WidgetState.selected}), AppTokens.onAccent);

    final seg = t.segmentedButtonTheme.style!;
    expect(
      seg.backgroundColor!.resolve({WidgetState.selected}),
      AppTokens.accentSurface,
    );
    expect(
      seg.foregroundColor!.resolve({WidgetState.selected}),
      AppTokens.accent,
    );

    expect(t.navigationBarTheme.indicatorColor, AppTokens.accentSurface);
    expect(t.navigationRailTheme.indicatorColor, AppTokens.accentSurface);
    expect(
      t.navigationBarTheme.iconTheme!.resolve({WidgetState.selected})!.color,
      AppTokens.accent,
    );
    expect(t.navigationRailTheme.selectedIconTheme!.color, AppTokens.accent);
    expect(t.tabBarTheme.indicatorColor, AppTokens.accent);
    expect(t.dividerTheme.color, AppTokens.border);
    expect(t.progressIndicatorTheme.color, AppTokens.accent);
    expect(t.progressIndicatorTheme.linearTrackColor, AppTokens.surface3);
  });

  test('disabledCheckboxUsesBorderNotAccent', () {
    final cb = buildAppTheme().checkboxTheme;
    const disabledSelected = {WidgetState.disabled, WidgetState.selected};
    expect(cb.fillColor!.resolve(disabledSelected), AppTokens.borderStrong);
    expect(cb.checkColor!.resolve(disabledSelected), AppTokens.textMuted);
    final side = (cb.side! as WidgetStateBorderSide).resolve({
      WidgetState.disabled,
    })!;
    expect(side.color, AppTokens.textSubtle);
    expect(side.width, 1);
  });

  test('uncheckedCheckboxOutlinePassesContrast', () {
    final side = (buildAppTheme().checkboxTheme.side! as WidgetStateBorderSide)
        .resolve({})!;
    expect(side.color, AppTokens.textMuted);
    expect(side.width, 2);
    expect(contrastRatio(side.color, AppTokens.surface) >= 3, isTrue);
  });

  test('disabledSwitchIsNotAccent', () {
    final sw = buildAppTheme().switchTheme;
    const on = {WidgetState.disabled, WidgetState.selected};
    const off = {WidgetState.disabled};
    expect(sw.trackColor!.resolve(on), AppTokens.accentSurface);
    expect(sw.thumbColor!.resolve(on), AppTokens.textSubtle);
    expect(sw.trackColor!.resolve(off), AppTokens.surface2);
    expect(sw.thumbColor!.resolve(off), AppTokens.textSubtle);
    expect(sw.trackColor!.resolve({WidgetState.selected}), AppTokens.accent);
  });

  test('popupMenuItemsUseBodySmall', () {
    final popup = buildAppTheme().popupMenuTheme;
    final enabled = popup.labelTextStyle!.resolve({})!;
    expect(enabled.fontSize, 13);
    expect(enabled.fontWeight, FontWeight.w400);
    expect(enabled.color, AppTokens.text);
    expect(
      popup.labelTextStyle!.resolve({WidgetState.disabled})!.color,
      AppTokens.textSubtle,
    );
  });

  testWidgets('selectedChipLabelIsAccent', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Material(
          child: Column(
            children: [
              FilterChip(
                label: const Text('fsel'),
                selected: true,
                onSelected: (_) {},
              ),
              FilterChip(
                label: const Text('funsel'),
                selected: false,
                onSelected: (_) {},
              ),
              ChoiceChip(
                label: const Text('csel'),
                selected: true,
                onSelected: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    Color? colourOf(String label) =>
        DefaultTextStyle.of(t.element(find.text(label))).style.color;

    expect(colourOf('fsel'), AppTokens.accent);
    expect(colourOf('csel'), AppTokens.accent);
    expect(colourOf('funsel'), AppTokens.textMuted);
  });
}
