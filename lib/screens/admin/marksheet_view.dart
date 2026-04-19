import 'package:flutter/material.dart';
import '../../pdf/marksheet_pdf.dart';

class MarksheetView extends StatelessWidget {
  final String name;
  final String course;
  final int rollNo;
  final String grade;
  final int marks;

  const MarksheetView({
    super.key,
    required this.name,
    required this.course,
    required this.rollNo,
    required this.grade,
    required this.marks,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Marksheet")),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Card(
                elevation: 5,
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        "AcadLink",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "College Management System",
                        textAlign: TextAlign.center,
                      ),
                      const Divider(height: 32),
                      Text("Name: $name", style: const TextStyle(fontSize: 16)),
                      Text(
                        "Roll No: $rollNo",
                        style: const TextStyle(fontSize: 16),
                      ),
                      Text(
                        "Course: $course",
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 24),
                      Table(
                        border: TableBorder.all(color: Colors.grey.shade300),
                        columnWidths: const {
                          0: FlexColumnWidth(2),
                          1: FlexColumnWidth(1),
                          2: FlexColumnWidth(1),
                        },
                        children: [
                          TableRow(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                            ),
                            children: const [
                              Padding(
                                padding: EdgeInsets.all(12),
                                child: Text(
                                  "Subject",
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.all(12),
                                child: Text(
                                  "Grade",
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.all(12),
                                child: Text(
                                  "Marks",
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                          TableRow(
                            children: [
                              const Padding(
                                padding: EdgeInsets.all(12),
                                child: Text(
                                  "Computer Science",
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(grade, textAlign: TextAlign.center),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  "$marks",
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        marks >= 50 ? "Result: PASS" : "Result: FAIL",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          color: marks >= 50 ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            MarksheetPdf.generate(
                              name: name,
                              course: course,
                              rollNo: rollNo,
                              grade: grade,
                              marks: marks,
                            );
                          },
                          child: const Text("Download / Print PDF"),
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
}
