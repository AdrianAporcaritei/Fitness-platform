import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/nutrition/diary/diary_note_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('changedNoteIsSavedWhenFieldIsDisposedWithoutBlur', (t) async {
    final saved = <String?>[];
    await t.pumpWidget(
      _app(
        DiaryNoteField(
          notes: 'Old',
          onSave: (n) async {
            saved.add(n);
            return true;
          },
        ),
      ),
    );
    await t.enterText(find.byKey(const Key('diary-note')), ' New ');
    await t.pumpWidget(_app(const SizedBox()));
    expect(saved, ['New']);
  });

  testWidgets('unchangedNoteIsNotSavedOnDispose', (t) async {
    final saved = <String?>[];
    await t.pumpWidget(
      _app(
        DiaryNoteField(
          notes: 'Old',
          onSave: (n) async {
            saved.add(n);
            return true;
          },
        ),
      ),
    );
    await t.pumpWidget(_app(const SizedBox()));
    expect(saved, isEmpty);
  });

  testWidgets('noteSavedOnBlurIsNotSavedAgainOnDispose', (t) async {
    final saved = <String?>[];
    await t.pumpWidget(
      _app(
        DiaryNoteField(
          notes: 'Old',
          onSave: (n) async {
            saved.add(n);
            return true;
          },
        ),
      ),
    );
    await t.enterText(find.byKey(const Key('diary-note')), 'New');
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pump();
    await t.pumpWidget(_app(const SizedBox()));
    expect(saved, ['New']);
  });

  testWidgets('failedSaveIsRetriedOnTheNextBlur', (t) async {
    final saved = <String?>[];
    await t.pumpWidget(
      _app(
        DiaryNoteField(
          notes: 'Old',
          onSave: (n) async {
            saved.add(n);
            return saved.length > 1;
          },
        ),
      ),
    );
    await t.enterText(find.byKey(const Key('diary-note')), 'New');
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pump();
    expect(saved, ['New']);
    await t.showKeyboard(find.byKey(const Key('diary-note')));
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pump();
    expect(saved, ['New', 'New']);
  });
}
