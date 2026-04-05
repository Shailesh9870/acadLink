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
      appBar: AppBar(title: Text("Marksheet")),
      body: Center(
        child: Card(
          elevation: 5,
          margin: EdgeInsets.all(20),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "AcadLink",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text("College Management System"),
                Divider(),

                SizedBox(height: 10),

                Text("Name: $name"),
                Text("Roll No: $rollNo"),
                Text("Course: $course"),

                SizedBox(height: 20),

                Table(
                  border: TableBorder.all(),
                  children: [
                    TableRow(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text("Subject"),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text("Grade"),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text("Marks"),
                        ),
                      ],
                    ),
                    TableRow(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text("Computer Science"),
                        ),
                        Padding(padding: EdgeInsets.all(8), child: Text(grade)),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text("$marks"),
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: 20),

                Text(
                  marks >= 50 ? "Result: PASS" : "Result: FAIL",
                  style: TextStyle(
                    fontSize: 18,
                    color: marks >= 50 ? Colors.green : Colors.red,
                  ),
                ),
                SizedBox(height: 20),

                ElevatedButton(
                  onPressed: () {
                    MarksheetPdf.generate(
                      name: name,
                      course: course,
                      rollNo: rollNo,
                      grade: grade,
                      marks: marks,
                    );
                  },
                  child: Text("Download / Print PDF"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
