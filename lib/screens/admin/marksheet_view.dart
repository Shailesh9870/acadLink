import 'package:flutter/material.dart';
import '../../pdf/marksheet_pdf.dart';

class MarksheetView extends StatelessWidget {
  final String name;
  final String course;
  final String rollNo;   // String for alphanumeric support
  final int semester;
  final List<Map<String, dynamic>> subjectMarks;
  final int totalMarks;
  final int maxMarks;
  final int percentage;
  final String overallGrade;

  const MarksheetView({
    super.key,
    required this.name,
    required this.course,
    required this.rollNo,
    required this.semester,
    required this.subjectMarks,
    required this.totalMarks,
    required this.maxMarks,
    required this.percentage,
    required this.overallGrade,
  });

  bool get isPassed {
    // Pass if percentage >= 40 and no subject below 40 (new grading scale)
    if (percentage < 40) return false;
    for (var sm in subjectMarks) {
      if ((sm['marks'] as int) < 40) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      appBar: AppBar(
        title: const Text("Marksheet Preview"),
        backgroundColor: const Color(0xFF0D1F35),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2332),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 🔷 HEADER
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Column(
                          children: [
                            Text(
                              "ACADLINK",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 3,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "College Management System",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "STATEMENT OF MARKS",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // 🔷 STUDENT INFO
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        child: Column(
                          children: [
                            _infoRow("Student Name", name),
                            const Divider(
                                height: 16, color: Colors.white12),
                            _infoRow("Roll Number", "$rollNo"),
                            const Divider(
                                height: 16, color: Colors.white12),
                            _infoRow("Course", course),
                            const Divider(
                                height: 16, color: Colors.white12),
                            _infoRow("Semester", "$semester"),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // 🔷 MARKS TABLE
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Table(
                          border: TableBorder.all(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          columnWidths: const {
                            0: FixedColumnWidth(50),
                            1: FlexColumnWidth(3),
                            2: FlexColumnWidth(1.5),
                            3: FlexColumnWidth(1.5),
                          },
                          children: [
                            // Header Row
                            TableRow(
                              decoration: const BoxDecoration(
                                color: Color(0xFF00C853),
                              ),
                              children: [
                                _tableHeader("S.No"),
                                _tableHeader("Subject"),
                                _tableHeader("Marks"),
                                _tableHeader("Grade"),
                              ],
                            ),

                            // Data Rows
                            ...subjectMarks.asMap().entries.map((entry) {
                              int i = entry.key;
                              var sm = entry.value;
                              return TableRow(
                                decoration: BoxDecoration(
                                  color: i.isEven
                                      ? Colors.white.withValues(alpha: 0.07)
                                      : Colors.white.withValues(alpha: 0.03),
                                ),
                                children: [
                                  _tableCell("${i + 1}"),
                                  _tableCell(sm['subject'],
                                      align: TextAlign.left),
                                  _tableCell("${sm['marks']} / 100"),
                                  _tableCell(sm['grade'],
                                      color: _gradeColor(sm['grade'])),
                                ],
                              );
                            }),

                            // Total Row
                            TableRow(
                              decoration: BoxDecoration(
                                color:
                                    Colors.white.withValues(alpha: 0.1),
                              ),
                              children: [
                                _tableCell(""),
                                _tableCell("Total",
                                    bold: true,
                                    align: TextAlign.left),
                                _tableCell("$totalMarks / $maxMarks",
                                    bold: true),
                                _tableCell(overallGrade,
                                    bold: true,
                                    color: _gradeColor(overallGrade)),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 🔷 SUMMARY ROW
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _summaryItem("Total", "$totalMarks / $maxMarks"),
                            _dividerVertical(),
                            _summaryItem("Percentage", "$percentage%"),
                            _dividerVertical(),
                            _summaryItem("Grade", overallGrade),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // 🔷 RESULT
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isPassed
                                ? [
                                    const Color(0xFF2E7D32),
                                    const Color(0xFF43A047)
                                  ]
                                : [
                                    const Color(0xFFC62828),
                                    const Color(0xFFE53935)
                                  ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            isPassed ? "✅ RESULT: PASS" : "❌ RESULT: FAIL",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // 🔷 DOWNLOAD BUTTON
                      SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            MarksheetPdf.generate(
                              name: name,
                              rollNo: rollNo,
                              course: course,
                              semester: semester,
                              subjectMarks: subjectMarks,
                              totalMarks: totalMarks,
                              maxMarks: maxMarks,
                              percentage: percentage,
                              overallGrade: overallGrade,
                            );
                          },
                          icon: const Icon(Icons.download),
                          label: const Text("Download / Print PDF"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1565C0),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // — Helper Widgets —

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.white54,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _tableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _tableCell(String text,
      {bool bold = false,
      Color? color,
      TextAlign align = TextAlign.center}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Text(
        text,
        textAlign: align,
        style: TextStyle(
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: color ?? Colors.white,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _summaryItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white54,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF00C853),
          ),
        ),
      ],
    );
  }

  Widget _dividerVertical() {
    return Container(
      width: 1,
      height: 36,
      color: Colors.white12,
    );
  }

  Color _gradeColor(String grade) {
    switch (grade) {
      case 'O':
        return const Color(0xFF00E5FF);
      case 'A+':
        return const Color(0xFF00E676);
      case 'A':
        return const Color(0xFF00C853);
      case 'B':
        return const Color(0xFF69F0AE);
      case 'C':
        return const Color(0xFFFFD740);
      case 'D':
        return const Color(0xFFFFAB40);
      default: // F
        return const Color(0xFFFF5252);
    }
  }
}
