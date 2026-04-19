import 'package:flutter/material.dart';
import 'admin/admin_home.dart';
import 'student_dashboard.dart';
import '../services/auth_service.dart';
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // 🔹 Controllers
  final rollController = TextEditingController();
  final studentPassController = TextEditingController();

  final adminUserController = TextEditingController();
  final adminPassController = TextEditingController();

  bool isStudent = true;
  bool isLoading = false;

  // 🔥 LOGIN FUNCTION
  void login() async {
    setState(() => isLoading = true);

    if (isStudent) {
      final roll = int.tryParse(rollController.text.trim());

      if (roll == null || studentPassController.text.isEmpty) {
        showError("Enter valid student credentials");
        setState(() => isLoading = false);
        return;
      }

      final student = await AuthService.loginStudent(
        roll,
        studentPassController.text,
      );

      setState(() => isLoading = false);

      if (student != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => StudentDashboard(rollNo: student['roll_no']),
          ),
        );
      } else {
        showError("Invalid Roll No or Password");
      }
    } else {
      if (adminUserController.text.isEmpty ||
          adminPassController.text.isEmpty) {
        showError("Enter admin credentials");
        setState(() => isLoading = false);
        return;
      }

      final success = await AuthService.loginAdmin(
        adminUserController.text,
        adminPassController.text,
      );

      setState(() => isLoading = false);

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => AdminHome()),
        );
      } else {
        showError("Invalid Admin Login");
      }
    }
  }

  // 🔹 ERROR SNACKBAR
  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    rollController.dispose();
    studentPassController.dispose();
    adminUserController.dispose();
    adminPassController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AcadLink Login")),
      body: SingleChildScrollView(
        child: Center(
          child: SingleChildScrollView(
            child: Card(
              margin: const EdgeInsets.all(20),
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.school, size: 60, color: Colors.indigo),
                    const SizedBox(height: 10),

                    Text(
                      isStudent ? "Student Login" : "Admin Login",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 🔹 STUDENT LOGIN UI
                    if (isStudent) ...[
                      TextField(
                        controller: rollController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Roll Number",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),

                      TextField(
                        controller: studentPassController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: "Password",
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ]
                    // 🔹 ADMIN LOGIN UI
                    else ...[
                      TextField(
                        controller: adminUserController,
                        decoration: const InputDecoration(
                          labelText: "Username",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),

                      TextField(
                        controller: adminPassController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: "Password",
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // 🔥 LOGIN BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : login,
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text("Login"),
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextButton(
                      onPressed: () {
                        print("Signup Clicked");
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => SignupPage()),
                        );
                      },
                      child: Text("Create new student account"),
                    ),

                    const SizedBox(height: 10),

                    // 🔄 SWITCH LOGIN
                    TextButton(
                      onPressed: () {
                        setState(() {
                          isStudent = !isStudent;
                        });
                      },
                      child: Text(
                        isStudent
                            ? "Switch to Admin Login"
                            : "Switch to Student Login",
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
}
