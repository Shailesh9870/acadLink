import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import 'marksheet_view.dart';

class GenerateMarksheetPage extends StatefulWidget {
  const GenerateMarksheetPage({super.key});

  @override
  _GenerateMarksheetPageState createState() => _GenerateMarksheetPageState();
}

class _GenerateMarksheetPageState extends State<GenerateMarksheetPage> {
  TextEditingController rollController = TextEditingController();

  String name = "";
  String course = "";
  String selectedGrade = "";
  int marks = 0;

  // Grade → Marks mapping
  final Map<String, int> gradeMarks = {
    "O": 90,
    "A+": 80,
    "A": 70,
    "B": 60,
    "C": 50,
  };

  Future<void> fetchStudent() async {
    int roll = int.tryParse(rollController.text) ?? 0;

    final student = await DatabaseHelper.getStudent(roll);

    if (student != null) {
      setState(() {
        name = student['name'];
        course = student['course'];
      });
    } else {
      setState(() {
        name = "Not Found";
        course = "";
      });
    }
  }

  void updateMarks(String grade) {
    setState(() {
      selectedGrade = grade;
      marks = gradeMarks[grade]!;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Generate Marksheet")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: rollController,
              decoration: InputDecoration(labelText: "Enter Roll Number"),
            ),

            SizedBox(height: 10),

            ElevatedButton(
              onPressed: fetchStudent,
              child: Text("Fetch Student"),
            ),

            SizedBox(height: 20),

            Text("Name: $name"),
            Text("Course: $course"),

            SizedBox(height: 20),

            DropdownButton<String>(
              hint: Text("Select Grade"),
              value: selectedGrade.isEmpty ? null : selectedGrade,
              items: gradeMarks.keys.map((grade) {
                return DropdownMenuItem(value: grade, child: Text(grade));
              }).toList(),
              onChanged: (value) {
                if (value != null) updateMarks(value);
              },
            ),

            SizedBox(height: 20),

            Text("Marks: $marks", style: TextStyle(fontSize: 18)),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                int roll = int.tryParse(rollController.text) ?? 0;

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MarksheetView(
                      name: name,
                      course: course,
                      rollNo: roll,
                      grade: selectedGrade,
                      marks: marks,
                    ),
                  ),
                );
              },
              child: Text("Generate Marksheet"),
            ),
          ],
        ),
      ),
    );
  }
}
