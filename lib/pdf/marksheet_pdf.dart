import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class MarksheetPdf {
  static Future<void> generate({
    required String name,
    required String course,
    required int rollNo,
    required String grade,
    required int marks,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(20),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // 🔷 HEADER
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text(
                        "ACADLINK",
                        style: pw.TextStyle(
                          fontSize: 26,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        "College Management System",
                        style: pw.TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),

                pw.SizedBox(height: 20),
                pw.Divider(),

                // 🔷 STUDENT INFO
                pw.Text("Name: $name"),
                pw.Text("Roll No: $rollNo"),
                pw.Text("Course: $course"),

                pw.SizedBox(height: 20),

                // 🔷 TABLE
                pw.Table(
                  border: pw.TableBorder.all(),
                  columnWidths: {
                    0: pw.FlexColumnWidth(3),
                    1: pw.FlexColumnWidth(2),
                    2: pw.FlexColumnWidth(2),
                  },
                  children: [
                    pw.TableRow(
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromInt(0xFFE0E0E0), // ✅ FIXED
                      ),
                      children: [
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            "Subject",
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            "Grade",
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            "Marks",
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                      ],
                    ),

                    // 🔹 DATA ROW
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text("Computer Science"),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(grade),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text("$marks"),
                        ),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 20),

                // 🔷 RESULT + SUMMARY
                pw.Text(
                  "Total Marks: $marks",
                  style: pw.TextStyle(fontSize: 14),
                ),

                pw.Text(
                  "Percentage: $marks%", // ✅ FIXED
                  style: pw.TextStyle(fontSize: 14),
                ),

                pw.SizedBox(height: 10),

                pw.Text(
                  marks >= 50 ? "Result: PASS" : "Result: FAIL",
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 40),

                // 🔷 SIGNATURE
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text("Date: __________"),
                    pw.Text("Signature: __________"),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    // 🔥 Preview + Print
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'marksheet_$rollNo.pdf',
    );
  }
}
