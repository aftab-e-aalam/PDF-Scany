import 'dart:io';
import 'dart:ui';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfService {
  /// Combine images into a single PDF, one image per page, centered & scaled.
  static Future<List<int>> imagesToPdf(List<File> images) async {
    final PdfDocument document = PdfDocument();
    for (final File imageFile in images) {
      final PdfPage page = document.pages.add();
      final PdfBitmap image = PdfBitmap(imageFile.readAsBytesSync());
      final Size pageSize = page.getClientSize();

      final double imageAspect = image.width / image.height;
      final double pageAspect = pageSize.width / pageSize.height;
      double width, height;
      if (imageAspect > pageAspect) {
        width = pageSize.width;
        height = width / imageAspect;
      } else {
        height = pageSize.height;
        width = height * imageAspect;
      }
      final double x = (pageSize.width - width) / 2;
      final double y = (pageSize.height - height) / 2;

      page.graphics.drawImage(image, Rect.fromLTWH(x, y, width, height));
    }
    final List<int> bytes = await document.save();
    document.dispose();
    return bytes;
  }

  /// Merge PDFs by copying every page (as a template) into one new document,
  /// in the given order. (This Syncfusion version has no direct merge() call.)
  static Future<List<int>> mergePdfs(List<File> pdfFiles) async {
    final PdfDocument newDocument = PdfDocument();
    for (final File file in pdfFiles) {
      final PdfDocument loadedDocument = PdfDocument(inputBytes: file.readAsBytesSync());
      for (int i = 0; i < loadedDocument.pages.count; i++) {
        final PdfTemplate template = loadedDocument.pages[i].createTemplate();
        newDocument.pages.add().graphics.drawPdfTemplate(template, Offset.zero);
      }
      loadedDocument.dispose();
    }
    final List<int> bytes = await newDocument.save();
    newDocument.dispose();
    return bytes;
  }

  /// Split every page into its own single-page PDF.
  static Future<List<MapEntry<String, List<int>>>> splitPdf(File pdfFile, String baseName) async {
    final PdfDocument document = PdfDocument(inputBytes: pdfFile.readAsBytesSync());
    final List<MapEntry<String, List<int>>> pages = [];

    for (int i = 0; i < document.pages.count; i++) {
      final PdfDocument newDoc = PdfDocument();
      newDoc.pages.add().graphics.drawPdfTemplate(
            document.pages[i].createTemplate(),
            Offset.zero,
          );
      final List<int> bytes = await newDoc.save();
      pages.add(MapEntry('${baseName}_page_${i + 1}.pdf', bytes));
      newDoc.dispose();
    }
    document.dispose();
    return pages;
  }

  /// Rotate every page by a fixed angle.
  static Future<List<int>> rotatePdf(File pdfFile, PdfPageRotateAngle angle) async {
    final PdfDocument document = PdfDocument(inputBytes: pdfFile.readAsBytesSync());
    for (int i = 0; i < document.pages.count; i++) {
      document.pages[i].rotation = angle;
    }
    final List<int> bytes = await document.save();
    document.dispose();
    return bytes;
  }

  /// Basic stream-level compression.
  static Future<List<int>> compressPdf(File pdfFile) async {
    final PdfDocument document = PdfDocument(inputBytes: pdfFile.readAsBytesSync());
    document.compressionLevel = PdfCompressionLevel.best;
    document.fileStructure.incrementalUpdate = false;
    final List<int> bytes = await document.save();
    document.dispose();
    return bytes;
  }
}