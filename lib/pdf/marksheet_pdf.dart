import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class MarksheetPdf {
  static Future<void> generate({
    required String name,
    required String course,
    required String rollNo,  // String for alphanumeric support
    required int semester,
    required List<Map<String, dynamic>> subjectMarks,
    required int totalMarks,
    required int maxMarks,
    required int percentage,
    required String overallGrade,
  }) async {
    final pdf = pw.Document();

    // Check pass/fail: overall >= 40% AND no subject below 40
    bool isPassed = percentage >= 40;
    for (var sm in subjectMarks) {
      if ((sm['marks'] as int) < 40) isPassed = false;
    }

    final date = DateFormat('dd MMM yyyy').format(DateTime.now());

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // 🔷 HEADER
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.symmetric(vertical: 16),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(width: 2),
                ),
                child: pw.Column(
                  children: [
                    pw.Text(
                      "ACADLINK",
                      style: pw.TextStyle(
                        fontSize: 28,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 4,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      "College Management System",
                      style: const pw.TextStyle(fontSize: 12),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                          horizontal: 20, vertical: 6),
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromInt(0xFFE0E0E0),
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Text(
                        "STATEMENT OF MARKS",
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 24),

              // 🔷 STUDENT DETAILS
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                ),
                child: pw.Column(
                  children: [
                    _pdfInfoRow("Student Name", name),
                    pw.Divider(height: 12, color: PdfColors.grey300),
                    _pdfInfoRow("Roll Number", "$rollNo"),
                    pw.Divider(height: 12, color: PdfColors.grey300),
                    _pdfInfoRow("Course", course),
                    pw.Divider(height: 12, color: PdfColors.grey300),
                    _pdfInfoRow("Semester", "$semester"),
                  ],
                ),
              ),

              pw.SizedBox(height: 24),

              // 🔷 MARKS TABLE
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey400),
                columnWidths: {
                  0: const pw.FixedColumnWidth(50),
                  1: const pw.FlexColumnWidth(3),
                  2: const pw.FlexColumnWidth(1.5),
                  3: const pw.FlexColumnWidth(1.5),
                },
                children: [
                  // Header
                  pw.TableRow(
                    decoration: pw.BoxDecoration(
                      color: PdfColor.fromInt(0xFF2E7D32),
                    ),
                    children: [
                      _pdfTableHeader("S.No"),
                      _pdfTableHeader("Subject"),
                      _pdfTableHeader("Marks"),
                      _pdfTableHeader("Grade"),
                    ],
                  ),

                  // Data rows
                  ...subjectMarks.asMap().entries.map((entry) {
                    int i = entry.key;
                    var sm = entry.value;
                    return pw.TableRow(
                      decoration: pw.BoxDecoration(
                        color: i.isEven
                            ? PdfColors.white
                            : PdfColor.fromInt(0xFFF5F5F5),
                      ),
                      children: [
                        _pdfTableCell("${i + 1}"),
                        _pdfTableCell("${sm['subject']}",
                            align: pw.TextAlign.left),
                        _pdfTableCell("${sm['marks']} / 100"),
                        _pdfTableCell("${sm['grade']}"),
                      ],
                    );
                  }),

                  // Total row
                  pw.TableRow(
                    decoration: pw.BoxDecoration(
                      color: PdfColor.fromInt(0xFFE8E8E8),
                    ),
                    children: [
                      _pdfTableCell(""),
                      _pdfTableCell("Total",
                          bold: true, align: pw.TextAlign.left),
                      _pdfTableCell("$totalMarks / $maxMarks", bold: true),
                      _pdfTableCell(overallGrade, bold: true),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 20),

              // 🔷 SUMMARY
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    _pdfSummaryItem("Total Marks", "$totalMarks / $maxMarks"),
                    _pdfSummaryItem("Percentage", "$percentage%"),
                    _pdfSummaryItem("Grade", overallGrade),
                  ],
                ),
              ),

              pw.SizedBox(height: 16),

              // 🔷 RESULT
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.symmetric(vertical: 12),
                decoration: pw.BoxDecoration(
                  color: isPassed
                      ? PdfColor.fromInt(0xFF2E7D32)
                      : PdfColor.fromInt(0xFFC62828),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Center(
                  child: pw.Text(
                    isPassed ? "RESULT: PASS" : "RESULT: FAIL",
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                ),
              ),

              pw.SizedBox(height: 40),

              // 🔷 FOOTER
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Date: $date",
                      style: const pw.TextStyle(fontSize: 12)),
                  pw.Column(
                    children: [
                      pw.Container(
                        width: 120,
                        height: 1,
                        color: PdfColors.black,
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text("Authorized Signature",
                          style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    // 🔥 Preview + Share/Download
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'marksheet_${rollNo}_sem$semester.pdf',
    );
  }

  // — PDF Helper Widgets —

  static pw.Widget _pdfInfoRow(String label, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 12,
            color: PdfColors.grey700,
          ),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  static pw.Widget _pdfTableHeader(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
          fontSize: 12,
        ),
      ),
    );
  }

  static pw.Widget _pdfTableCell(String text,
      {bool bold = false, pw.TextAlign align = pw.TextAlign.center}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          fontSize: 11,
        ),
      ),
    );
  }

  static pw.Widget _pdfSummaryItem(String label, String value) {
    return pw.Column(
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey600,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
