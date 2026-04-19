import 'package:flutter/material.dart';
import '../../database/database_helper.dart';

class AdminAnalyticsPage extends StatefulWidget {
  @override
  _AdminAnalyticsPageState createState() => _AdminAnalyticsPageState();
}

class _AdminAnalyticsPageState extends State<AdminAnalyticsPage> {
  int students = 0;
  int courses = 0;
  int subjects = 0;
  int pass = 0;
  int fail = 0;

  @override
  void initState() {
    super.initState();
    loadAnalytics();
  }

  Future<void> loadAnalytics() async {
    final s = await DatabaseHelper.getStudentCount();
    final c = await DatabaseHelper.getCourseCount();
    final sub = await DatabaseHelper.getSubjectCount();
    final result = await DatabaseHelper.getResultStats();

    setState(() {
      students = s;
      courses = c;
      subjects = sub;
      pass = result["pass"]!;
      fail = result["fail"]!;
    });
  }

  Widget statCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 30, color: color),
              SizedBox(height: 10),
              Text(title),
              SizedBox(height: 5),
              Text(
                value,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget progressBar(String label, int value, int total, Color color) {
    double percent = total == 0 ? 0 : value / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$label ($value)"),
        SizedBox(height: 5),
        LinearProgressIndicator(value: percent),
        SizedBox(height: 10),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalResults = pass + fail;

    return Scaffold(
      appBar: AppBar(title: Text("Admin Analytics")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔥 TOP STATS
            Row(
              children: [
                statCard("Students", "$students", Icons.people, Colors.blue),
                statCard("Courses", "$courses", Icons.book, Colors.green),
                statCard(
                  "Subjects",
                  "$subjects",
                  Icons.menu_book,
                  Colors.orange,
                ),
              ],
            ),

            SizedBox(height: 20),

            // 🔥 PASS FAIL
            Card(
              elevation: 5,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      "Result Overview",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 15),

                    progressBar("Pass", pass, totalResults, Colors.green),
                    progressBar("Fail", fail, totalResults, Colors.red),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // 🔥 REFRESH BUTTON
            ElevatedButton.icon(
              onPressed: loadAnalytics,
              icon: Icon(Icons.refresh),
              label: Text("Refresh Data"),
            ),
          ],
        ),
      ),
    );
  }
}
