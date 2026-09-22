import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../data/models/worksheet_model.dart';

class WorksheetPdfService {
  static Future<void> generateAndPrintWorksheet(WorksheetModel worksheet, {String childName = ''}) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'LittleSpark Learning Worksheet',
                        style: pw.TextStyle(
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.purple800,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        '${worksheet.category} — ${worksheet.title}',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blueGrey800,
                        ),
                      ),
                    ],
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.purple300, width: 1.5),
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                    ),
                    child: pw.Text(
                      'Score: ____ / ${worksheet.questions.length}',
                      style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Divider(color: PdfColors.purple200, thickness: 2),
              pw.SizedBox(height: 10),

              // Student Info Bar
              pw.Row(
                children: [
                  pw.Text('Student Name: ', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  pw.Text(
                    childName.isNotEmpty ? childName : '___________________________',
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                  pw.Spacer(),
                  pw.Text('Date: ', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  pw.Text('____________________', style: const pw.TextStyle(fontSize: 12)),
                ],
              ),
              pw.SizedBox(height: 16),

              // Instructions Box
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                  border: pw.Border.all(color: PdfColors.grey300),
                ),
                child: pw.Text(
                  'Instructions: ${worksheet.instructions}',
                  style: pw.TextStyle(fontSize: 11, fontStyle: pw.FontStyle.italic, color: PdfColors.grey800),
                ),
              ),
              pw.SizedBox(height: 20),

              // Questions List
              ...List.generate(worksheet.questions.length, (index) {
                final q = worksheet.questions[index];
                return pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 18),
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey200),
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        children: [
                          pw.Container(
                            width: 24,
                            height: 24,
                            decoration: const pw.BoxDecoration(
                              shape: pw.BoxShape.circle,
                              color: PdfColors.purple100,
                            ),
                            child: pw.Center(
                              child: pw.Text(
                                '${index + 1}',
                                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.purple900),
                              ),
                            ),
                          ),
                          pw.SizedBox(width: 8),
                          pw.Expanded(
                            child: pw.Text(
                              q,
                              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 10),
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(left: 32),
                        child: pw.Row(
                          children: [
                            pw.Text('Answer: [   ]   ', style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700)),
                            pw.Text('My Notes: _____________________________________', style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey500)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),

              pw.Spacer(),
              // Footer
              pw.Divider(color: PdfColors.grey300),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('LittleSpark — 100% Free Children Educational Platform', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                  pw.Text('Keep Learning & Having Fun! ⭐', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: '${worksheet.id}_worksheet.pdf',
    );
  }
}
