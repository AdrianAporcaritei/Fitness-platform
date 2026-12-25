import 'package:ana_fit_lab/core/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/avatar_finders.dart';
import '../../support/widget_harness.dart';

Future<void> _pump(WidgetTester t, String name, [String? avatar]) =>
    pumpWidgetInApp(
      t,
      Center(
        child: UserAvatar(name: name, avatar: avatar),
      ),
    );

String? _text(WidgetTester t) {
  final found = find.descendant(
    of: find.byType(UserAvatar),
    matching: find.byType(Text),
  );
  return found.evaluate().isEmpty ? null : t.widget<Text>(found).data;
}

void main() {
  testWidgets('shows the chosen icon', (t) async {
    await _pump(t, 'Ana Pop', 'coach-bear');
    expect(avatarImage('coach-bear'), findsOneWidget);
    expect(_text(t), isNull);
    expect(t.takeException(), isNull);
  });

  testWidgets('decodes the icon at the size it is drawn', (t) async {
    await _pump(t, 'Ana Pop', 'coach-bear');
    int? width() {
      final circle = t.widget<CircleAvatar>(find.byType(CircleAvatar));
      return (circle.backgroundImage! as ResizeImage).width;
    }

    expect(width(), 36);
    t.view.devicePixelRatio = 2;
    await t.pump();
    expect(width(), 72);
  });

  testWidgets('shows initials without an avatar', (t) async {
    for (final (name, initials) in const [
      ('Ana Pop', 'AP'),
      ('Ana-Maria Pop', 'AP'),
      (' ana  maria pop ', 'AP'),
      ('Ana', 'A'),
      ('', ''),
      ('   ', ''),
    ]) {
      await _pump(t, name);
      expect(_text(t), initials, reason: '"$name"');
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('shows initials for an unknown avatar', (t) async {
    await _pump(t, 'Ana Pop', 'not-shipped-yet');
    expect(_text(t), 'AP');
    expect(
      t.widget<CircleAvatar>(find.byType(CircleAvatar)).backgroundImage,
      isNull,
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('says nothing to a screen reader', (t) async {
    final semantics = t.ensureSemantics();
    await _pump(t, 'Ana Pop');
    expect(find.bySemanticsLabel(RegExp('AP')), findsNothing);
    semantics.dispose();
  });
}
