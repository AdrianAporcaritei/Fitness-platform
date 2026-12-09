import 'package:ana_fit_lab/core/theme/tokens.dart';
import 'package:ana_fit_lab/core/ui/app_snack.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/widget_harness.dart';

Widget _launcher(SnackKind kind, {SnackBarAction? action}) => Builder(
  builder: (context) => TextButton(
    onPressed: () => showAppSnack(context, 'Hello', kind: kind, action: action),
    child: const Text('go'),
  ),
);

void main() {
  const cases = {
    SnackKind.success: (
      Icons.check_circle_outline,
      AppTokens.success,
      'Success',
    ),
    SnackKind.error: (Icons.error_outline, AppTokens.errorText, 'Error'),
    SnackKind.info: (Icons.info_outline, AppTokens.info, 'Information'),
  };

  for (final e in cases.entries) {
    testWidgets('showAppSnackShowsTextIconAndLabel ${e.key.name}', (t) async {
      final semantics = t.ensureSemantics();
      await pumpWidgetInApp(t, _launcher(e.key));
      await t.tap(find.text('go'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('Hello'), findsOneWidget);
      final icon = t.widget<Icon>(find.byIcon(e.value.$1));
      expect(icon.color, e.value.$2);
      expect(find.bySemanticsLabel(e.value.$3), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('showAppSnackShowsAction', (t) async {
    await pumpWidgetInApp(
      t,
      _launcher(
        SnackKind.info,
        action: SnackBarAction(label: 'Undo', onPressed: () {}),
      ),
    );
    await t.tap(find.text('go'));
    await t.pump();
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('showAppSnackReplacesTheCurrentOne', (t) async {
    await pumpWidgetInApp(
      t,
      Builder(
        builder: (context) => TextButton(
          onPressed: () {
            showAppSnack(context, 'first');
            showAppSnack(context, 'second');
          },
          child: const Text('go'),
        ),
      ),
    );
    await t.tap(find.text('go'));
    await t.pump();
    expect(find.text('first'), findsNothing);
    expect(find.text('second'), findsOneWidget);
  });

  for (final e in cases.entries) {
    testWidgets('showAppSnackOnWorksAfterTheCallerIsGone ${e.key.name}', (
      t,
    ) async {
      final present = ValueNotifier(true);
      ScaffoldMessengerState? messenger;
      await pumpWidgetInApp(
        t,
        ValueListenableBuilder<bool>(
          valueListenable: present,
          builder: (context, on, _) => on
              ? Builder(
                  builder: (context) {
                    messenger = ScaffoldMessenger.of(context);
                    return const Text('child');
                  },
                )
              : const Text('other'),
        ),
      );
      present.value = false;
      await t.pump();
      expect(find.text('child'), findsNothing);
      showAppSnackOn(messenger!, 'Late', kind: e.key);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('Late'), findsOneWidget);
      expect(find.byIcon(e.value.$1), findsOneWidget);
    });
  }
}
