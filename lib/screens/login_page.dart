import 'package:flutter/material.dart';
import 'admin_dashboard.dart';
import 'student_dashboard.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("AcadLink Login")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "AcadLink - College Management System",
              style: TextStyle(fontSize: 22),
            ),
            SizedBox(height: 20),

            ElevatedButton(
              child: Text("Admin Login"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AdminDashboard()),
                );
              },
            ),

            SizedBox(height: 10),

            ElevatedButton(
              child: Text("Student Login"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => StudentDashboard()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
