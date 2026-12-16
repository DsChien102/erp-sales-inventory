import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

/// Tiện ích in / chia sẻ PDF phiếu nhận hàng (chép khuôn `SalesPdfRunner` — không import chéo feature).
abstract final class ReceiptPdfRunner {
  static Future<void> share({
    required BuildContext context,
    required Uint8List bytes,
    required String filename,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!context.mounted) return;

    final box = context.findRenderObject() as RenderBox?;
    final bounds = (box != null && box.hasSize && box.attached)
        ? (box.localToGlobal(Offset.zero) & box.size)
        : Rect.zero;

    await Printing.sharePdf(
      bytes: bytes,
      filename: filename,
      bounds: bounds,
    );
  }

  static Future<void> print({
    required BuildContext context,
    required Uint8List bytes,
    required String name,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!context.mounted) return;

    await Printing.layoutPdf(
      onLayout: (format) async => bytes,
      name: name,
    );
  }
}
