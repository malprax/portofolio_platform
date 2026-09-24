// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:html' as html;

/// Web implementation using Blob URL and native print dialog for reliable PDF export
Future<void> exportPdfHtml({
  required String htmlContent,
  required String filename,
}) async {
  try {
    // 1. Bersihkan iframe lama jika pernah ada
    final existing = html.document.getElementById('pddikti-pdf-print-iframe');
    if (existing != null) {
      existing.remove();
    }

    // 2. Buat Blob URL berbasis HTML UTF-8 (menghindari limit & blokir data: URI Chrome)
    final blob = html.Blob([htmlContent], 'text/html;charset=utf-8');
    final blobUrl = html.Url.createObjectUrlFromBlob(blob);

    // 3. Buka jendela dokumen cetak resmi (dipicu langsung dalam user gesture)
    final dynamic printWindow = html.window.open(blobUrl, '_blank');
    try {
      printWindow?.focus();
    } catch (_) {}

    // 4. Cadangkan iframe cetak jika popup tidak otomatis memicu dialog
    final iframe = html.IFrameElement()
      ..id = 'pddikti-pdf-print-iframe'
      ..style.position = 'fixed'
      ..style.bottom = '0'
      ..style.right = '0'
      ..style.width = '10px'
      ..style.height = '10px'
      ..style.border = 'none'
      ..style.opacity = '0.01'
      ..src = blobUrl;

    html.document.body?.append(iframe);

    iframe.onLoad.listen((_) {
      Timer(const Duration(milliseconds: 400), () {
        try {
          final dynamic win = iframe.contentWindow;
          win?.focus();
          win?.print();
        } catch (_) {}
      });
    });
  } catch (e) {
    // Fallback darurat: download anchor
    final blob = html.Blob([htmlContent], 'text/html;charset=utf-8');
    final blobUrl = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: blobUrl)
      ..target = '_blank'
      ..download = filename;
    html.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
  }
}
