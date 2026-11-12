import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import 'progress_test_support.dart';

Finder _field(String label) => find.widgetWithText(TextFormField, label);

Future<void> _openAdd(WidgetTester t) async {
  await t.tap(find.text('Add measurement'));
  await t.pumpAndSettle();
}

Future<void> _save(WidgetTester t) async {
  await t.tap(find.widgetWithText(FilledButton, 'Save'));
  await t.pumpAndSettle();
}

Map<String, dynamic> _json(Object? data) =>
    jsonDecode(jsonEncode(data)) as Map<String, dynamic>;

void main() {
  testWidgets('dialogAcceptsDecimalComma', (t) async {
    Map<String, dynamic>? sent;
    final api = await openProgress(
      t,
      more: (api) => api.on('POST', '/clients/c1/measurements', (r) {
        sent = _json(r.data);
        return FakeResponse.json(201, measurementJson());
      }),
    );
    await _openAdd(t);
    await t.enterText(_field('Weight (kg)'), '72,4');
    await _save(t);
    expect(sent!['weightKg'], 72.4);
    expect(sent!['measuredOn'], startsWith('2026-10-11'));
    expect(sent!['waistCm'], isNull);
    expect(sent!['notes'], isNull);
    // Dialog closed and the page reloaded.
    expect(find.byType(Dialog), findsNothing);
    expect(listQueries(api), hasLength(2));
  });

  testWidgets('emptyShowsNeedValue', (t) async {
    final api = await openProgress(t);
    await _openAdd(t);
    await t.enterText(_field('Notes'), 'Only a note');
    await _save(t);
    expect(find.text('Enter at least one value'), findsOneWidget);
    expect(api.count('POST', '/clients/c1/measurements'), 0);
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('invalidNumber', (t) async {
    final api = await openProgress(t);
    await _openAdd(t);
    await t.enterText(_field('Weight (kg)'), '7x');
    await _save(t);
    expect(find.text('Enter a number'), findsOneWidget);
    expect(api.count('POST', '/clients/c1/measurements'), 0);
  });

  testWidgets('nonFiniteAndExponentRejected', (t) async {
    final api = await openProgress(t);
    await _openAdd(t);
    for (final text in ['Infinity', 'NaN', '1e3']) {
      await t.enterText(_field('Weight (kg)'), text);
      await _save(t);
      expect(find.text('Enter a number'), findsOneWidget, reason: text);
    }
    expect(api.count('POST', '/clients/c1/measurements'), 0);
  });

  testWidgets('noFutureDates', (t) async {
    await openProgress(t);
    await _openAdd(t);
    await t.tap(_field('Date'));
    await t.pumpAndSettle();
    final picker = t.widget<DatePickerDialog>(find.byType(DatePickerDialog));
    expect(picker.lastDate, DateTime(2026, 10, 11));
    expect(picker.initialDate, DateTime(2026, 10, 11));
  });

  testWidgets('serverFieldErrorOnField', (t) async {
    await openProgress(
      t,
      more: (api) => api.on(
        'POST',
        '/clients/c1/measurements',
        (_) => FakeResponse.problem(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'waistCm', 'code': 'OUT_OF_RANGE'},
          ],
        ),
      ),
    );
    await _openAdd(t);
    await t.enterText(_field('Waist'), '5');
    await _save(t);
    final waist = t.widget<TextField>(
      find.descendant(of: _field('Waist'), matching: find.byType(TextField)),
    );
    expect(
      waist.decoration!.errorText,
      'This value is out of the allowed range.',
    );
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('serverErrorWithoutFieldShowsBanner', (t) async {
    await openProgress(
      t,
      more: (api) => api.on(
        'POST',
        '/clients/c1/measurements',
        (_) => FakeResponse.problem(404, 'CLIENT_NOT_FOUND'),
      ),
    );
    await _openAdd(t);
    await t.enterText(_field('Weight (kg)'), '72');
    await _save(t);
    expect(
      find.text('This client is no longer linked to you.'),
      findsOneWidget,
    );
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('editPrefills', (t) async {
    Map<String, dynamic>? sent;
    final api = await openProgress(
      t,
      items: [
        measurementJson(
          measuredOn: '2026-10-02',
          weightKg: 72.4,
          waistCm: 80,
          notes: 'Gym scale',
        ),
      ],
      more: (api) => api.on('PUT', '/clients/c1/measurements/m1', (r) {
        sent = _json(r.data);
        return FakeResponse.json(200, measurementJson());
      }),
    );
    await t.tap(find.byIcon(Icons.more_vert));
    await t.pumpAndSettle();
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    final dialog = find.byType(Dialog);
    expect(
      find.descendant(of: dialog, matching: find.text('72.4')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('80')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('Gym scale')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('Oct 2, 2026')),
      findsOneWidget,
    );
    await t.enterText(_field('Weight (kg)'), '72.1');
    await _save(t);
    expect(sent!['weightKg'], 72.1);
    expect(sent!['waistCm'], 80);
    expect(sent!['notes'], 'Gym scale');
    expect(sent!['measuredOn'], startsWith('2026-10-02'));
    expect(api.count('POST', '/clients/c1/measurements'), 0);
    expect(listQueries(api), hasLength(2));
  });

  testWidgets('editPrefillsDecimalCommaInRomanian', (t) async {
    await openProgress(
      t,
      locale: 'ro',
      items: [measurementJson(weightKg: 72.4)],
    );
    await t.tap(find.byIcon(Icons.more_vert));
    await t.pumpAndSettle();
    await t.tap(find.text('Editează'));
    await t.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(Dialog), matching: find.text('72,4')),
      findsOneWidget,
    );
  });

  testWidgets('bodyCompositionSaves', (t) async {
    Map<String, dynamic>? sent;
    await openProgress(
      t,
      more: (api) => api.on('POST', '/clients/c1/measurements', (r) {
        sent = _json(r.data);
        return FakeResponse.json(201, measurementJson());
      }),
    );
    await _openAdd(t);
    await t.enterText(_field('Fat mass (kg)'), '14,3');
    await t.enterText(_field('Muscle mass (%)'), '41.2');
    await t.enterText(_field('Muscle mass (kg)'), '30,5');
    await _save(t);
    expect(sent!['fatMassKg'], 14.3);
    expect(sent!['musclePct'], 41.2);
    expect(sent!['muscleMassKg'], 30.5);
    expect(sent!['weightKg'], isNull);
    expect(find.byType(Dialog), findsNothing);
  });
}
