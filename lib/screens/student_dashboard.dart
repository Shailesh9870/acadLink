import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../database/database_helper.dart';
import 'login_page.dart';

class StudentDashboard extends StatefulWidget {
  final int rollNo;

  const StudentDashboard({super.key, required this.rollNo});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard>
    with SingleTickerProviderStateMixin {
  Map<String, dynamic>? student;
  List<Map<String, dynamic>> marksData = [];

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    )..forward();

    loadData();
  }

  Future<void> loadData() async {
    final data = await DatabaseHelper.getStudent(widget.rollNo);

    if (data != null) {
      final marks = await DatabaseHelper.getMarks(data['id']);

      setState(() {
        student = data;
        marksData = marks;
      });
    }
  }

  int get percentage {
    if (marksData.isEmpty) return 0;
    final total = marksData
        .map((e) => e['marks'] as int)
        .reduce((a, b) => a + b);
    return total ~/ marksData.length;
  }

  String get grade {
    int p = percentage;
    if (p >= 90) return "A+";
    if (p >= 80) return "A";
    if (p >= 70) return "B";
    if (p >= 60) return "C";
    if (p >= 50) return "D";
    return "F";
  }

  void logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (student == null) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 29, 112, 113),
              Color.fromARGB(255, 151, 195, 55),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 🔥 HEADER
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Welcome, ${student!['name']}",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    IconButton(
                      icon: Icon(Icons.logout, color: Colors.white),
                      onPressed: logout,
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: EdgeInsets.all(16),
                  children: [
                    // 🔥 GLASS CARD
                    glassCard(
                      child: Column(
                        children: [
                          Text(
                            "Performance",
                            style: TextStyle(color: Colors.white),
                          ),
                          SizedBox(height: 20),

                          CircularPercentIndicator(
                            radius: 80,
                            lineWidth: 10,
                            percent: percentage / 100,
                            animation: true,
                            center: Text(
                              "$percentage%",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                              ),
                            ),
                            progressColor: Colors.greenAccent,
                          ),

                          SizedBox(height: 10),

                          Text(
                            "Grade: $grade",
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),

                    // 🔥 SUBJECT LIST
                    glassCard(
                      child: Column(
                        children: [
                          Text(
                            "Subjects",
                            style: TextStyle(color: Colors.white),
                          ),
                          SizedBox(height: 10),

                          ...marksData.map((m) {
                            return ListTile(
                              title: Text(
                                m['subject'],
                                style: TextStyle(color: Colors.white),
                              ),
                              trailing: Text(
                                "${m['marks']}",
                                style: TextStyle(color: Colors.white),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔥 GLASSMORPHISM CARD
  Widget glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: child,
        ),
      ),
    );
  }
}
