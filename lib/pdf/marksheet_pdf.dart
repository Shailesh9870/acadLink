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
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "AcadLink",
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text("College Management System"),
              pw.Divider(),

              pw.SizedBox(height: 10),

              pw.Text("Name: $name"),
              pw.Text("Roll No: $rollNo"),
              pw.Text("Course: $course"),

              pw.SizedBox(height: 20),

              pw.Table(
                border: pw.TableBorder.all(),
                children: [
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: pw.EdgeInsets.all(8),
                        child: pw.Text("Subject"),
                      ),
                      pw.Padding(
                        padding: pw.EdgeInsets.all(8),
                        child: pw.Text("Grade"),
                      ),
                      pw.Padding(
                        padding: pw.EdgeInsets.all(8),
                        child: pw.Text("Marks"),
                      ),
                    ],
                  ),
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

              pw.Text(
                marks >= 50 ? "Result: PASS" : "Result: FAIL",
                style: pw.TextStyle(fontSize: 18),
              ),
            ],
          );
        },
      ),
    );

    try {
      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename: 'marksheet_$rollNo.pdf',
      );
    } catch (e) {
      print('Error printing PDF: $e');
      rethrow;
    }
  }
}
