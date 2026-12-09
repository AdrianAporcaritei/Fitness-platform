import 'package:ana_fit_lab/core/ui/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/widget_harness.dart';

void main() {
  testWidgets('statusBadgeUsesKindColours', (t) async {
    for (final kind in StatusKind.values) {
      await pumpWidgetInApp(t, StatusBadge(kind, 'Label'));
      final c = statusColours(kind);
      final text = t.widget<Text>(find.text('Label'));
      expect(text.style!.color, c.fg);
      expect(text.style!.fontWeight, FontWeight.w600);
      final theme = Theme.of(t.element(find.text('Label')));
      expect(text.style!.fontSize, theme.textTheme.labelMedium!.fontSize);
      final box = t.widget<DecoratedBox>(
        find.ancestor(
          of: find.text('Label'),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect((box.decoration as BoxDecoration).color, c.bg);
    }
  });

  testWidgets('statusBadgeLongLabelEllipsizes', (t) async {
    await pumpWidgetInApp(
      t,
      const SizedBox(
        width: 90,
        child: StatusBadge(StatusKind.warning, 'În pauză temporară a relației'),
      ),
    );
    expect(t.takeException(), isNull);
    final text = t.widget<Text>(find.byType(Text));
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
  });
}
