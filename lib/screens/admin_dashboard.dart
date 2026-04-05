import 'package:flutter/material.dart';
import '../widgets/dashboard_card.dart';
import 'admin/add_course_page.dart';
import 'admin/generate_marksheet_page.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Admin Dashboard")),
      body: Center(
        child: Wrap(
          spacing: 20,
          runSpacing: 20,
          children: [
            DashboardCard(
              title: "Add Course",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddCoursePage()),
                );
              },
            ),
            DashboardCard(
              title: "Generate Marksheet",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => GenerateMarksheetPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
