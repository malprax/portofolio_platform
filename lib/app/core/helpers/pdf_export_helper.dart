import 'pdf_export_stub.dart'
    if (dart.library.html) 'pdf_export_web.dart';

class PdfExportHelper {
  static Future<void> triggerDownloadOrPrint({
    required String htmlContent,
    required String filename,
  }) async {
    await exportPdfHtml(htmlContent: htmlContent, filename: filename);
  }
}
