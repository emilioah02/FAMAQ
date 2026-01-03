/// Servicio de generación de PDF para cotizaciones FAMAQ
library;

import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../domain/entities/quote.dart';
import '../../domain/entities/app_settings.dart';

class PdfService {
  static const PdfColor _primaryColor = PdfColor.fromInt(0xFF1A237E);
  static const PdfColor _accentColor = PdfColor.fromInt(0xFF303F9F);

  Future<Uint8List> generateQuotePdf({
    required Quote quote,
    required AppSettings settings,
    Uint8List? logoBytes,
  }) async {
    final pdf = pw.Document();

    // En Web, usar fuentes base para evitar problemas con AssetManifest
    pw.Font fontRegular;
    pw.Font fontBold;

    if (kIsWeb) {
      // Usar fuentes Helvetica (incorporadas en PDF) para Web
      fontRegular = pw.Font.helvetica();
      fontBold = pw.Font.helveticaBold();
    } else {
      // En móvil/desktop, usar Google Fonts
      fontRegular = await PdfGoogleFonts.nunitoSansRegular();
      fontBold = await PdfGoogleFonts.nunitoSansBold();
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          _buildHeader(quote, settings, logoBytes, fontRegular, fontBold),
          pw.SizedBox(height: 20),
          _buildClientSection(quote, fontRegular, fontBold),
          pw.SizedBox(height: 20),
          _buildDatesSection(quote, fontRegular, fontBold),
          pw.SizedBox(height: 20),
          _buildItemsTable(quote, fontRegular, fontBold),
          pw.SizedBox(height: 20),
          _buildTotalsSection(quote, settings, fontRegular, fontBold),
          if (quote.notes != null && quote.notes!.isNotEmpty) ...[
            pw.SizedBox(height: 20),
            _buildNotesSection(quote, fontRegular, fontBold),
          ],
          pw.SizedBox(height: 20),
          _buildTermsSection(quote, fontRegular, fontBold),
        ],
        footer: (context) => _buildFooter(context, settings, fontRegular),
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildHeader(
    Quote quote,
    AppSettings settings,
    Uint8List? logoBytes,
    pw.Font fontRegular,
    pw.Font fontBold,
  ) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Logo
        if (logoBytes != null)
          pw.Container(
            width: 70,
            height: 70,
            child: pw.Image(pw.MemoryImage(logoBytes)),
          )
        else
          pw.Container(
            width: 70,
            height: 70,
            decoration: pw.BoxDecoration(
              color: _primaryColor,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Center(
              child: pw.Text(
                'F',
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 36,
                  color: PdfColors.white,
                ),
              ),
            ),
          ),
        pw.SizedBox(width: 16),
        // Company info
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                settings.companyName,
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 22,
                  color: _primaryColor,
                ),
              ),
              pw.Text(
                'Implementos Agricolas',
                style: pw.TextStyle(
                  font: fontRegular,
                  fontSize: 12,
                  color: PdfColors.grey600,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                settings.companyPhone,
                style: pw.TextStyle(font: fontRegular, fontSize: 10),
              ),
              pw.Text(
                settings.companyEmail,
                style: pw.TextStyle(font: fontRegular, fontSize: 10),
              ),
              if (settings.companyAddress.isNotEmpty)
                pw.Text(
                  settings.companyAddress,
                  style: pw.TextStyle(font: fontRegular, fontSize: 10),
                ),
            ],
          ),
        ),
        // Quote info
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              'COTIZACION',
              style: pw.TextStyle(
                font: fontBold,
                fontSize: 24,
                color: _primaryColor,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: pw.BoxDecoration(
                color: _accentColor,
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text(
                quote.folio,
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 14,
                  color: PdfColors.white,
                ),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: pw.BoxDecoration(
                color: _getStatusColor(quote.status),
                borderRadius: pw.BorderRadius.circular(12),
              ),
              child: pw.Text(
                quote.status.displayName,
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 10,
                  color: PdfColors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildClientSection(
    Quote quote,
    pw.Font fontRegular,
    pw.Font fontBold,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'CLIENTE',
            style: pw.TextStyle(
              font: fontBold,
              fontSize: 10,
              color: PdfColors.grey600,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            quote.client.name,
            style: pw.TextStyle(font: fontBold, fontSize: 14),
          ),
          if (quote.client.company != null)
            pw.Text(
              quote.client.company!,
              style: pw.TextStyle(font: fontRegular, fontSize: 11),
            ),
          pw.Text(
            quote.client.email,
            style: pw.TextStyle(font: fontRegular, fontSize: 11),
          ),
          pw.Text(
            quote.client.phone,
            style: pw.TextStyle(font: fontRegular, fontSize: 11),
          ),
          if (quote.client.address != null)
            pw.Text(
              quote.client.address!,
              style: pw.TextStyle(font: fontRegular, fontSize: 11),
            ),
        ],
      ),
    );
  }

  pw.Widget _buildDatesSection(
    Quote quote,
    pw.Font fontRegular,
    pw.Font fontBold,
  ) {
    return pw.Row(
      children: [
        pw.Expanded(
          child: _buildInfoBox(
            'Fecha de emision',
            _formatDate(quote.createdAt),
            fontRegular,
            fontBold,
          ),
        ),
        pw.SizedBox(width: 16),
        pw.Expanded(
          child: _buildInfoBox(
            'Valido hasta',
            _formatDate(quote.expiresAt),
            fontRegular,
            fontBold,
          ),
        ),
        pw.SizedBox(width: 16),
        pw.Expanded(
          child: _buildInfoBox(
            'Vigencia',
            '${quote.validityDays} dias',
            fontRegular,
            fontBold,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildInfoBox(
    String label,
    String value,
    pw.Font fontRegular,
    pw.Font fontBold,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              font: fontRegular,
              fontSize: 9,
              color: PdfColors.grey600,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(font: fontBold, fontSize: 12),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildItemsTable(
    Quote quote,
    pw.Font fontRegular,
    pw.Font fontBold,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'DETALLE',
          style: pw.TextStyle(
            font: fontBold,
            fontSize: 10,
            color: PdfColors.grey600,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300),
          columnWidths: {
            0: const pw.FlexColumnWidth(3),
            1: const pw.FlexColumnWidth(1),
            2: const pw.FlexColumnWidth(1.5),
            3: const pw.FlexColumnWidth(1.5),
          },
          children: [
            // Header
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey200),
              children: [
                _tableHeader('Producto', fontBold),
                _tableHeader('Cant.', fontBold),
                _tableHeader('P. Unit.', fontBold),
                _tableHeader('Subtotal', fontBold),
              ],
            ),
            // Items
            ...quote.items.map((item) => pw.TableRow(
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        item.product.name,
                        style: pw.TextStyle(font: fontRegular, fontSize: 11),
                      ),
                      pw.Text(
                        item.product.sku,
                        style: pw.TextStyle(
                          font: fontRegular,
                          fontSize: 9,
                          color: PdfColors.grey500,
                        ),
                      ),
                      if (item.discountPercent > 0)
                        pw.Text(
                          'Descuento: ${item.discountPercent.toStringAsFixed(0)}%',
                          style: pw.TextStyle(
                            font: fontRegular,
                            fontSize: 9,
                            color: PdfColors.green700,
                          ),
                        ),
                    ],
                  ),
                ),
                _tableCell('${item.quantity}', fontRegular),
                _tableCell('\$${item.unitPrice.toStringAsFixed(2)}', fontRegular),
                _tableCell('\$${item.total.toStringAsFixed(2)}', fontRegular),
              ],
            )),
          ],
        ),
      ],
    );
  }

  pw.Widget _tableHeader(String text, pw.Font fontBold) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: fontBold, fontSize: 11),
      ),
    );
  }

  pw.Widget _tableCell(String text, pw.Font fontRegular) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: fontRegular, fontSize: 11),
      ),
    );
  }

  pw.Widget _buildTotalsSection(
    Quote quote,
    AppSettings settings,
    pw.Font fontRegular,
    pw.Font fontBold,
  ) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        width: 250,
        child: pw.Column(
          children: [
            _buildTotalRow(
              'Subtotal',
              '\$${quote.subtotal.toStringAsFixed(2)}',
              fontRegular,
              fontBold,
            ),
            _buildTotalRow(
              'IVA (${quote.taxRate.toStringAsFixed(0)}%)',
              '\$${quote.taxAmount.toStringAsFixed(2)}',
              fontRegular,
              fontBold,
            ),
            pw.Divider(color: PdfColors.grey400),
            _buildTotalRow(
              'TOTAL',
              '\$${quote.total.toStringAsFixed(2)} ${settings.currency}',
              fontRegular,
              fontBold,
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _buildTotalRow(
    String label,
    String value,
    pw.Font fontRegular,
    pw.Font fontBold, {
    bool isTotal = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              font: isTotal ? fontBold : fontRegular,
              fontSize: isTotal ? 14 : 11,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              font: isTotal ? fontBold : fontRegular,
              fontSize: isTotal ? 14 : 11,
              color: isTotal ? _primaryColor : null,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildNotesSection(
    Quote quote,
    pw.Font fontRegular,
    pw.Font fontBold,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'NOTAS',
          style: pw.TextStyle(
            font: fontBold,
            fontSize: 10,
            color: PdfColors.grey600,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: PdfColors.amber50,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Text(
            quote.notes!,
            style: pw.TextStyle(font: fontRegular, fontSize: 11),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildTermsSection(
    Quote quote,
    pw.Font fontRegular,
    pw.Font fontBold,
  ) {
    final terms = quote.termsAndConditions ??
        '- Vigencia: ${quote.validityDays} dias\n'
        '- Precios sujetos a cambio sin previo aviso\n'
        '- Garantia de 1 ano por defectos de fabricacion\n'
        '- Tiempo de entrega: consultar disponibilidad';

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue50,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Terminos y Condiciones',
            style: pw.TextStyle(font: fontBold, fontSize: 11),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            terms,
            style: pw.TextStyle(
              font: fontRegular,
              fontSize: 10,
              color: PdfColors.grey700,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildFooter(
    pw.Context context,
    AppSettings settings,
    pw.Font fontRegular,
  ) {
    return pw.Container(
      alignment: pw.Alignment.center,
      margin: const pw.EdgeInsets.only(top: 10),
      child: pw.Column(
        children: [
          pw.Divider(color: PdfColors.grey300),
          pw.SizedBox(height: 8),
          pw.Text(
            '${settings.companyName} - ${settings.companyEmail} - ${settings.companyPhone}',
            style: pw.TextStyle(
              font: fontRegular,
              fontSize: 9,
              color: PdfColors.grey500,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Pagina ${context.pageNumber} de ${context.pagesCount}',
            style: pw.TextStyle(
              font: fontRegular,
              fontSize: 9,
              color: PdfColors.grey500,
            ),
          ),
        ],
      ),
    );
  }

  PdfColor _getStatusColor(QuoteStatus status) {
    switch (status) {
      case QuoteStatus.draft:
        return PdfColors.grey600;
      case QuoteStatus.sent:
        return PdfColors.blue600;
      case QuoteStatus.accepted:
        return PdfColors.green600;
      case QuoteStatus.rejected:
        return PdfColors.red600;
      case QuoteStatus.expired:
        return PdfColors.orange600;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  /// Abre el diálogo de impresión/compartir del sistema
  Future<void> printQuote({
    required Quote quote,
    required AppSettings settings,
    Uint8List? logoBytes,
  }) async {
    final pdfBytes = await generateQuotePdf(
      quote: quote,
      settings: settings,
      logoBytes: logoBytes,
    );

    await Printing.layoutPdf(
      onLayout: (_) async => pdfBytes,
      name: '${quote.folio}.pdf',
    );
  }

  /// Comparte el PDF usando el sistema de compartir nativo
  Future<void> shareQuote({
    required Quote quote,
    required AppSettings settings,
    Uint8List? logoBytes,
  }) async {
    final pdfBytes = await generateQuotePdf(
      quote: quote,
      settings: settings,
      logoBytes: logoBytes,
    );

    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: '${quote.folio}.pdf',
    );
  }
}
