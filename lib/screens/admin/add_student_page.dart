import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import 'package:flutter/material.dart';
import '../../database/database_helper.dart';

class AddStudentPage extends StatefulWidget {
  @override
  _AddStudentPageState createState() => _AddStudentPageState();
}

class _AddStudentPageState extends State<AddStudentPage> {
  final rollController = TextEditingController();
  final nameController = TextEditingController();
  final semesterController = TextEditingController();

  List<Map<String, dynamic>> courses = [];
  String? selectedCourse;

  @override
  void initState() {
    super.initState();
    loadCourses();
  }

  Future<void> loadCourses() async {
    final data = await DatabaseHelper.getCourses();
    setState(() {
      courses = data;
    });
  }

  void saveStudent() async {
    int? roll = int.tryParse(rollController.text);
    int? semester = int.tryParse(semesterController.text);

    if (roll == null ||
        nameController.text.isEmpty ||
        selectedCourse == null ||
        semester == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Fill all fields properly")));
      return;
    }

    await DatabaseHelper.addStudent(
      rollNo: roll,
      name: nameController.text,
      course: selectedCourse!,
      semester: semester,
      password: '',
    );

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Student Added Successfully")));

    rollController.clear();
    nameController.clear();
    semesterController.clear();

    setState(() {
      selectedCourse = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        elevation: 5,
        margin: EdgeInsets.all(20),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Add Student",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                SizedBox(height: 20),

                TextField(
                  controller: rollController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Roll Number",
                    border: OutlineInputBorder(),
                  ),
                ),

                SizedBox(height: 15),

                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: "Student Name",
                    border: OutlineInputBorder(),
                  ),
                ),

                SizedBox(height: 15),

                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: "Select Course",
                    border: OutlineInputBorder(),
                  ),
                  value: selectedCourse,
                  items: courses.map((course) {
                    return DropdownMenuItem<String>(
                      value: course['course_name'],
                      child: Text(course['course_name']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCourse = value;
                    });
                  },
                ),

                SizedBox(height: 15),

                TextField(
                  controller: semesterController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Semester",
                    border: OutlineInputBorder(),
                  ),
                ),

                SizedBox(height: 20),

                ElevatedButton(
                  onPressed: saveStudent,
                  child: Text("Save Student"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
