import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ana_fit_lab/core/widgets/qr_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr/qr.dart' as qr;

import '../../support/widget_harness.dart';

const _text =
    'otpauth://totp/Ana%20Fit%20Lab:ana%40example.ro'
    '?secret=JBSWY3DPEHPK3PXPJBSWY3DPEHPK3PXP&issuer=Ana%20Fit%20Lab';
const _margin = 4;

/// The painted pixels: `true` where dark. Fails on anything but black or white.
Future<({List<List<bool>> dark, int side})> _pixels(
  WidgetTester t, {
  required double size,
  double pixelRatio = 1,
}) async {
  await pumpWidgetInApp(
    t,
    Align(
      alignment: Alignment.topLeft,
      child: RepaintBoundary(
        key: const Key('qr'),
        child: QrCode(data: _text, size: size),
      ),
    ),
  );
  t.view.devicePixelRatio = pixelRatio;
  await t.pump();
  final boundary = t.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('qr')),
  );
  late ByteData bytes;
  late int side;
  await t.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    side = image.width;
    bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    image.dispose();
  });
  return (
    side: side,
    dark: [
      for (var y = 0; y < side; y++)
        [
          for (var x = 0; x < side; x++)
            switch (bytes.getUint32((y * side + x) * 4)) {
              0x000000FF => true,
              0xFFFFFFFF => false,
              final other => throw TestFailure(
                'pixel $x,$y is ${other.toRadixString(16)}',
              ),
            },
        ],
    ],
  );
}

void main() {
  final expected = qr.QrImage(
    qr.QrCode(
      payload: qr.QrPayload.fromString(_text),
      errorCorrectLevel: qr.QrErrorCorrectLevel.medium,
    ),
  );
  final count = expected.moduleCount;

  for (final (size, ratio) in [(240.0, 1.0), (200.0, 1.5), (200.0, 3.0)]) {
    testWidgets('paints the squares of the qr package on white, in whole '
        'pixels ($size at $ratio)', (t) async {
      final image = await _pixels(t, size: size, pixelRatio: ratio);
      final module = image.side ~/ (count + 2 * _margin);
      final start =
          (image.side - module * (count + 2 * _margin)) ~/ 2 + _margin * module;
      expect(module, greaterThanOrEqualTo(3));
      for (var y = 0; y < image.side; y++) {
        for (var x = 0; x < image.side; x++) {
          final row = (y - start) ~/ module;
          final column = (x - start) ~/ module;
          final inside =
              y >= start && x >= start && row < count && column < count;
          expect(
            image.dark[y][x],
            inside && expected.isDark(row, column),
            reason: 'pixel $x,$y',
          );
        }
      }
    });
  }

  testWidgets('has a label for screen readers, without the content', (t) async {
    final semantics = t.ensureSemantics();
    await pumpWidgetInApp(t, const Center(child: QrCode(data: _text)));
    expect(find.bySemanticsLabel('QR code'), findsOneWidget);
    expect(t.getSize(find.byType(QrCode)), const Size.square(200));
    semantics.dispose();
  });

  testWidgets('follows a change of the text', (t) async {
    await pumpWidgetInApp(t, const Center(child: QrCode(data: 'A')));
    final paint = find.descendant(
      of: find.byType(QrCode),
      matching: find.byType(CustomPaint),
    );
    final before = t.widget<CustomPaint>(paint).painter!;
    await pumpWidgetInApp(t, const Center(child: QrCode(data: 'B')));
    final after = t.widget<CustomPaint>(paint).painter!;
    expect(after.shouldRepaint(before), isTrue);
  });
}
