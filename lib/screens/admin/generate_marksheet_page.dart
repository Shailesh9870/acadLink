import 'package:flutter/material.dart';
import '../../database/database_helper.dart';

class GenerateMarksheetPage extends StatefulWidget {
  @override
  _GenerateMarksheetPageState createState() => _GenerateMarksheetPageState();
}

class _GenerateMarksheetPageState extends State<GenerateMarksheetPage> {
  List<Map<String, dynamic>> students = [];
  List<Map<String, dynamic>> subjects = [];

  int? selectedStudentId; // ✅ FIXED
  Map<String, dynamic>? selectedStudent;

  Map<String, TextEditingController> controllers = {};

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  // 🔹 LOAD STUDENTS
  Future<void> loadStudents() async {
    final data = await DatabaseHelper.getAllStudents();

    setState(() {
      students = data;
      loading = false;
    });
  }

  // 🔹 LOAD SUBJECTS
  Future<void> loadSubjects(String course) async {
    final data = await DatabaseHelper.getSubjects(course);

    controllers.clear();

    for (var s in data) {
      controllers[s['subject_name']] = TextEditingController();
    }

    setState(() {
      subjects = data;
    });
  }

  // 🔹 SAVE MARKS
  Future<void> saveMarks() async {
    if (selectedStudentId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Select student first")));
      return;
    }

    for (var entry in controllers.entries) {
      int marks = int.tryParse(entry.value.text) ?? 0;

      await DatabaseHelper.saveMark(selectedStudentId!, entry.key, marks);
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Marks Saved Successfully")));
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: EdgeInsets.all(20),
      child: Card(
        elevation: 5,
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                "Generate Marksheet",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 20),

              // 🔥 STUDENT DROPDOWN (FIXED)
              DropdownButtonFormField<int>(
                decoration: InputDecoration(
                  labelText: "Select Student",
                  border: OutlineInputBorder(),
                ),
                value: students.any((s) => s['id'] == selectedStudentId)
                    ? selectedStudentId
                    : null,
                items: students.map((student) {
                  return DropdownMenuItem<int>(
                    value: student['id'],
                    child: Text(
                      "${student['name']} (Roll: ${student['roll_no']})",
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedStudentId = value;

                    selectedStudent = students.firstWhere(
                      (s) => s['id'] == value,
                    );

                    subjects = [];
                  });

                  if (selectedStudent != null) {
                    loadSubjects(selectedStudent!['course']);
                  }
                },
              ),

              SizedBox(height: 20),

              // 🔥 SUBJECT INPUTS
              if (subjects.isEmpty) Text("Select student to load subjects"),

              if (subjects.isNotEmpty)
                Expanded(
                  child: ListView(
                    children: subjects.map((s) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: TextField(
                          controller: controllers[s['subject_name']],
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: s['subject_name'],
                            border: OutlineInputBorder(),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

              SizedBox(height: 10),

              // 🔥 SAVE BUTTON
              ElevatedButton(onPressed: saveMarks, child: Text("Save Marks")),
            ],
          ),
        ),
      ),
    );
  }
}
