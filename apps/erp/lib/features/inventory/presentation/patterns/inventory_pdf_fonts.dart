import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class InventoryPdfFonts {
  const InventoryPdfFonts({
    required this.regular,
    required this.bold,
    required this.mono,
    required this.monoBold,
  });

  final pw.Font regular;
  final pw.Font bold;
  final pw.Font mono;
  final pw.Font monoBold;
}

Future<InventoryPdfFonts> loadInventoryPdfFonts() async {
  try {
    final regular = await rootBundle.load(
      'packages/c45_design_system/assets/fonts/ttf_Inter/Inter-Regular.ttf',
    );
    final bold = await rootBundle.load(
      'packages/c45_design_system/assets/fonts/ttf_Inter/Inter-Bold.ttf',
    );
    final mono = await rootBundle.load(
      'packages/c45_design_system/assets/fonts/ttf_JetBrainsMono/JetBrainsMono-Regular.ttf',
    );
    final monoBold = await rootBundle.load(
      'packages/c45_design_system/assets/fonts/ttf_JetBrainsMono/JetBrainsMono-Bold.ttf',
    );
    return InventoryPdfFonts(
      regular: pw.Font.ttf(regular),
      bold: pw.Font.ttf(bold),
      mono: pw.Font.ttf(mono),
      monoBold: pw.Font.ttf(monoBold),
    );
  } catch (_) {
    try {
      return InventoryPdfFonts(
        regular: await PdfGoogleFonts.robotoRegular(),
        bold: await PdfGoogleFonts.robotoBold(),
        mono: await PdfGoogleFonts.robotoMonoRegular(),
        monoBold: await PdfGoogleFonts.robotoMonoBold(),
      );
    } catch (_) {
      return InventoryPdfFonts(
        regular: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
        mono: pw.Font.courier(),
        monoBold: pw.Font.courierBold(),
      );
    }
  }
}
