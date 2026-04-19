import 'package:college_management_system/screens/student_dashboard.dart';
import 'package:college_management_system/utils/hash_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final rollController = TextEditingController();
  final nameController = TextEditingController();
  final courseController = TextEditingController();
  final semController = TextEditingController();
  final passController = TextEditingController();

  void signup() async {
    int? roll = int.tryParse(rollController.text);
    int? sem = int.tryParse(semController.text);

    if (roll == null ||
        nameController.text.isEmpty ||
        courseController.text.isEmpty ||
        sem == null ||
        passController.text.isEmpty) {
      showMsg("Fill all fields");
      return;
    }

    // 🔥 CHECK DUPLICATE FIRST
    final exists = await DatabaseHelper.getStudent(roll);

    if (exists != null) {
      showMsg("Student with this Roll No already exists");
      return;
    }

    // 🔥 CREATE STUDENT
    await DatabaseHelper.addStudent(
      rollNo: roll,
      name: nameController.text,
      course: courseController.text,
      semester: sem,
      password: passController.text,
    );

    showMsg("Signup successful");

    // 🔥 AUTO LOGIN → DIRECT DASHBOARD
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => StudentDashboard(rollNo: roll)),
    );
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Card(
              margin: EdgeInsets.all(20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 10,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.person_add, size: 60, color: Colors.green),
                    SizedBox(height: 10),

                    Text(
                      "Create Account",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 20),

                    buildField(rollController, "Roll No", TextInputType.number),
                    buildField(nameController, "Name"),
                    buildField(courseController, "Course"),
                    buildField(semController, "Semester", TextInputType.number),

                    TextField(
                      controller: passController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: "Password",
                        border: OutlineInputBorder(),
                      ),
                    ),

                    SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: signup,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.all(14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text("Signup"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildField(
    TextEditingController c,
    String label, [
    TextInputType type = TextInputType.text,
  ]) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}
