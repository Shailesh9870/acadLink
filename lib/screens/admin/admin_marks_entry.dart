import 'package:flutter/material.dart';
import '../../database/database_helper.dart';

class AdminMarksEntry extends StatefulWidget {
  @override
  _AdminMarksEntryState createState() => _AdminMarksEntryState();
}

class _AdminMarksEntryState extends State<AdminMarksEntry> {
  final rollController = TextEditingController();

  Map<String, dynamic>? student;
  List subjects = [];
  Map<String, TextEditingController> controllers = {};

  Future<void> fetchStudent() async {
    final data = await DatabaseHelper.getStudent(
      rollController.text.trim(),
    );

    if (data != null) {
      final subs = await DatabaseHelper.getSubjectsBySemester(
        data['course'],
        data['semester'],
      );

      setState(() {
        student = data;
        subjects = subs;

        controllers.clear();
        for (var s in subjects) {
          controllers[s['subject_name']] = TextEditingController();
        }
      });
    }
  }

  Future<void> saveMarks() async {
    for (var s in subjects) {
      final subject = s['subject_name'];
      final marks = int.parse(controllers[subject]!.text);

      await DatabaseHelper.saveMark(
        student!['id'],
        subject,
        marks,
      );
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Marks Saved")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Marks Entry")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: rollController,
              decoration: InputDecoration(labelText: "Enter Roll No"),
            ),
            ElevatedButton(
              onPressed: fetchStudent,
              child: Text("Fetch Student"),
            ),

            if (student != null) ...[
              SizedBox(height: 20),
              Text("Name: ${student!['name']}"),

              Expanded(
                child: ListView(
                  children: subjects.map((s) {
                    final subject = s['subject_name'];
                    return TextField(
                      controller: controllers[subject],
                      decoration:
                          InputDecoration(labelText: "$subject Marks"),
                      keyboardType: TextInputType.number,
                    );
                  }).toList(),
                ),
              ),

              ElevatedButton(
                onPressed: saveMarks,
                child: Text("Save Marks"),
              )
            ]
          ],
        ),
      ),
    );
  }
}