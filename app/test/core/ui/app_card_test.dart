import 'package:ana_fit_lab/core/ui/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/widget_harness.dart';

void main() {
  testWidgets('appCardTapRunsOnTapAndClipsInk', (t) async {
    var taps = 0;
    await pumpWidgetInApp(
      t,
      AppCard(onTap: () => taps++, child: const Text('x')),
    );
    expect(find.byType(Card), findsOneWidget);
    await t.tap(find.text('x'));
    expect(taps, 1);
    final ink = t.widget<InkWell>(find.byType(InkWell));
    expect(ink.borderRadius, BorderRadius.circular(12));
  });

  testWidgets('appCardWithoutOnTapHasNoInkWell and default padding', (t) async {
    await pumpWidgetInApp(t, const AppCard(child: Text('x')));
    expect(find.byType(InkWell), findsNothing);
    final padding = t.widget<Padding>(
      find.ancestor(of: find.text('x'), matching: find.byType(Padding)).first,
    );
    expect(padding.padding, const EdgeInsets.all(16));
  });
}
