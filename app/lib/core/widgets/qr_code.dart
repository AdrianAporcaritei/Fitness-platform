import 'package:flutter/material.dart';
import 'package:qr/qr.dart' as qr;

import '../l10n/app_localizations.dart';

/// [data] as a QR code, drawn on the device: dark squares on white whatever
/// the theme, with the empty margin of four squares that scanners need.
/// [data] may be a secret: it is not part of the label for screen readers.
class QrCode extends StatefulWidget {
  const QrCode({super.key, required this.data, this.size = 200});

  final String data;

  /// Side of the white square, margin included.
  final double size;

  @override
  State<QrCode> createState() => _QrCodeState();
}

class _QrCodeState extends State<QrCode> {
  late qr.QrImage _image = _encode();

  qr.QrImage _encode() => qr.QrImage(
    qr.QrCode(
      payload: qr.QrPayload.fromString(widget.data),
      errorCorrectLevel: qr.QrErrorCorrectLevel.medium,
    ),
  );

  @override
  void didUpdateWidget(QrCode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) _image = _encode();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      image: true,
      label: AppLocalizations.of(context).qrCodeLabel,
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _QrPainter(_image, MediaQuery.devicePixelRatioOf(context)),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.image, this.pixelRatio);

  final qr.QrImage image;
  final double pixelRatio;

  static const _margin = 4;

  @override
  void paint(Canvas canvas, Size size) {
    // Hard edges: smoothed ones would leave light seams between squares.
    final paint = Paint()
      ..isAntiAlias = false
      ..color = Colors.white;
    canvas.drawRect(Offset.zero & size, paint);

    // Whole device pixels per square, centred, so every square is as wide as
    // the others; the rest widens the margin.
    final count = image.moduleCount;
    final side = (size.width * pixelRatio).floor();
    final pixels = side ~/ (count + 2 * _margin);
    final square = pixels > 0
        ? pixels / pixelRatio
        : size.width / (count + 2 * _margin);
    final start = pixels > 0
        ? ((side - pixels * count) ~/ 2) / pixelRatio
        : square * _margin;
    paint.color = Colors.black;
    for (var row = 0; row < count; row++) {
      for (var column = 0; column < count; column++) {
        if (!image.isDark(row, column)) continue;
        canvas.drawRect(
          Rect.fromLTWH(
            start + column * square,
            start + row * square,
            square,
            square,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) =>
      oldDelegate.image != image || oldDelegate.pixelRatio != pixelRatio;
}
