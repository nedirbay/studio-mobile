import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class OrderPdf {
  static Future<Uint8List> generate(Map<String, dynamic> order) async {
    final pdf = pw.Document();
    // Using a font that comes with the OS or fallback.
    final theme = pw.ThemeData.withFont(
      base: await PdfGoogleFonts.robotoRegular(),
      bold: await PdfGoogleFonts.robotoBold(),
    );

    pdf.addPage(
      pw.Page(
        theme: theme,
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'SARGYT ŞERTNAMASY',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),

              // Key Info
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Sene: ${order['created_at'].toString().split(' ')[0]}',
                      ),
                      pw.Text('Sargyt №: ${order['id']}'),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Müşderi: ${order['customer_name']}'),
                      pw.Text('Tel: ${order['customer_phone']}'),
                    ],
                  ),
                ],
              ),
              pw.Divider(),
              pw.SizedBox(height: 10),

              // Days
              pw.Text(
                'Sargyt Edilen Günler:',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              ...((order['days'] as List).map((day) {
                return pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 10),
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Sene: ${day['date']} | Salgy: ${day['address']}',
                      ),
                      pw.Text('Bahasy: ${day['daily_price']} TMT'),
                      pw.SizedBox(height: 5),
                      if (day['equipments'] != null &&
                          (day['equipments'] as List).isNotEmpty)
                        pw.Text(
                          'Enjamlar: ${(day['equipments'] as List).map((e) => "${e['equipment_name']} (x${e['count']})").join(', ')}',
                          style: const pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey700,
                          ),
                        ),
                      if (day['services'] != null &&
                          (day['services'] as List).isNotEmpty)
                        pw.Text(
                          'Hyzmatlar: ${(day['services'] as List).map((s) => "${s['service_name']} (x${s['count']})").join(', ')}',
                          style: const pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey700,
                          ),
                        ),
                    ],
                  ),
                );
              }).toList()),

              pw.Divider(),

              // Financials
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Jemi: ${order['total_amount']} TMT',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text('Tölenen: ${order['paid_amount']} TMT'),
                      pw.Text(
                        'Galyndy: ${order['remaining_amount']} TMT',
                        style: pw.TextStyle(
                          color: order['remaining_amount'] > 0
                              ? PdfColors.red
                              : PdfColors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              pw.Spacer(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    children: [
                      pw.Container(
                        width: 100,
                        decoration: const pw.BoxDecoration(
                          border: pw.Border(bottom: pw.BorderSide()),
                        ),
                      ),
                      pw.Text('Müşderi goly'),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Container(
                        width: 100,
                        decoration: const pw.BoxDecoration(
                          border: pw.Border(bottom: pw.BorderSide()),
                        ),
                      ),
                      pw.Text('Jogapkär goly'),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}
