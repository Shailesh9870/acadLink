import 'package:flutter/material.dart';
import '../../database/database_helper.dart';

class AddCoursePage extends StatefulWidget {
  @override
  _AddCoursePageState createState() => _AddCoursePageState();
}

class _AddCoursePageState extends State<AddCoursePage> {
  TextEditingController courseController = TextEditingController();

  bool isLoading = false; // 🔥 loader

  void saveCourse() async {
    String courseName = courseController.text.trim();

    if (courseName.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Enter course name")));
      return;
    }

    try {
      await DatabaseHelper.addCourse(courseName);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Course Added Successfully")));

      courseController.clear();

      setState(() {}); // 🔥 refresh UI
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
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
                  "Add Course",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                SizedBox(height: 20),

                TextField(
                  controller: courseController,
                  decoration: InputDecoration(
                    labelText: "Course Name",
                    border: OutlineInputBorder(),
                  ),
                ),

                SizedBox(height: 20),

                isLoading
                    ? CircularProgressIndicator() // 🔥 loader
                    : ElevatedButton(
                        onPressed: saveCourse,
                        child: Text("Save Course"),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
