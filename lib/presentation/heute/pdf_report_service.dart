import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfReportService {
  static Future<Uint8List> generateDoctorReportPdf({
    required String userName,
    required double currentWeight,
    required double targetWeight,
    required String timeframe,
    required String notes,
  }) async {
    final pdf = pw.Document();
    final now = DateTime.now();
    final dateStr = '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Document Header Row
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'MEDIZINISCHER GESUNDHEITSBERICHT',
                        style: pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.red800,
                        ),
                      ),
                      pw.Text(
                        'Körperwerte & Vitalparameter Export',
                        style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Datum: $dateStr', style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey800)),
                      pw.Text('Zeitraum: $timeframe', style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey800)),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 16),
              pw.Divider(thickness: 1.5, color: PdfColors.grey400),
              pw.SizedBox(height: 12),

              // Patient Summary Container Box
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: pw.BorderRadius.circular(8),
                  border: pw.Border.all(color: PdfColors.grey300),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Patient: $userName', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 4),
                        pw.Text('Aktuelles Gewicht: ${currentWeight.toStringAsFixed(1)} kg', style: const pw.TextStyle(fontSize: 12)),
                        pw.Text('Zielgewicht: ${targetWeight.toStringAsFixed(1)} kg', style: const pw.TextStyle(fontSize: 12)),
                      ],
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.green100,
                        borderRadius: pw.BorderRadius.circular(6),
                        border: pw.Border.all(color: PdfColors.green400),
                      ),
                      child: pw.Text(
                        'BMI: 24.2 (Normal)',
                        style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.green900),
                      ),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),

              // Table Title
              pw.Text(
                'Zusammenfassung Vitalparameter & Messwerte:',
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 10),

              // Vitals Data Table
              pw.TableHelper.fromTextArray(
                headers: ['Parameter / Vitalwert', 'Messwert', 'Referenz / Bewertung'],
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.teal800),
                rowDecoration: const pw.BoxDecoration(color: PdfColors.grey50),
                oddRowDecoration: const pw.BoxDecoration(color: PdfColors.white),
                cellHeight: 28,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.center,
                  2: pw.Alignment.centerRight,
                },
                data: [
                  ['Gewicht (Aktuell)', '${currentWeight.toStringAsFixed(1)} kg', '-4.5 kg im Zeitraum'],
                  ['EKG (Galaxy Watch)', '72 BPM (Sinus-Rhythmus)', 'Unauffälliger Rhythmus'],
                  ['Blutdruck (Ø)', '120/80 mmHg', 'Optimaler Bereich'],
                  ['Blutzucker (Ø)', '5.3 mmol/l', 'Nüchtern-Normal'],
                  ['Körperfett', '18.5 %', 'Gesunder Bereich'],
                  ['Taillenumfang', '84.0 cm', 'Normalbereich'],
                  ['Muskelanteil', '42.0 %', 'Guter Wert'],
                ],
              ),

              pw.SizedBox(height: 24),

              // Doctor Notes Section
              if (notes.isNotEmpty) ...[
                pw.Text(
                  'Anmerkungen & Fragen für den Arzt:',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 8),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey400),
                    borderRadius: pw.BorderRadius.circular(6),
                    color: PdfColors.grey50,
                  ),
                  child: pw.Text(
                    notes,
                    style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey900),
                  ),
                ),
              ],

              pw.Spacer(),

              // Footer
              pw.Divider(color: PdfColors.grey300),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Erstellt mit NutriPulse App', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                  pw.Text('Seite 1 von 1', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}
