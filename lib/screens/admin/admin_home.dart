import 'package:flutter/material.dart';
import 'add_course_page.dart';
import 'add_student_page.dart';
import 'generate_marksheet_page.dart';
import '../login_page.dart';
import 'admin_analytics_page.dart';

class AdminHome extends StatefulWidget {
  @override
  _AdminHomeState createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int selectedIndex = 0;

  // 🔹 Pages
  final List<Widget> pages = [
    Center(child: Text("Welcome Admin", style: TextStyle(fontSize: 24))),
    AddCoursePage(),
    AddStudentPage(),
    GenerateMarksheetPage(),
    AdminAnalyticsPage(),
  ];

  // 🔹 Check Mobile
  bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  @override
  Widget build(BuildContext context) {
    bool mobile = isMobile(context);

    return Scaffold(
      appBar: mobile
          ? AppBar(
              title: Text("AcadLink Admin"),
              actions: [
                IconButton(
                  icon: Icon(Icons.logout),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => LoginPage()),
                    );
                  },
                ),
              ],
            )
          : null,

      // 📱 Drawer for Mobile
      drawer: mobile
          ? Drawer(
              child: Column(
                children: [
                  SizedBox(height: 40),
                  Text(
                    "AcadLink",
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                  SizedBox(height: 30),

                  buildMenuItem("Dashboard", Icons.dashboard, 0, mobile),
                  buildMenuItem("Add Course", Icons.add_box, 1, mobile),
                  buildMenuItem("Add Student", Icons.person_add, 2, mobile),
                  buildMenuItem("Marksheet", Icons.picture_as_pdf, 3, mobile),
                  buildMenuItem("Analytics", Icons.bar_chart, 4, mobile),

                  Spacer(), // 🔥 pushes logout to bottom

                  Divider(color: const Color.fromARGB(255, 137, 208, 115)),

                  ListTile(
                    leading: Icon(
                      Icons.logout,
                      color: const Color.fromARGB(255, 29, 27, 27),
                    ),
                    title: Text(
                      "Logout",
                      style: TextStyle(
                        color: const Color.fromARGB(255, 11, 11, 11),
                      ),
                    ),
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => LoginPage()),
                      );
                    },
                  ),

                  SizedBox(height: 20),
                ],
              ),
            )
          : null,

      body: mobile
          ? pages[selectedIndex]
          : Row(
              children: [
                // 💻 Sidebar (Desktop)
                Container(
                  width: 220,
                  color: Color.fromARGB(255, 68, 171, 99),
                  child: Column(
                    children: [
                      SizedBox(height: 40),
                      Text(
                        "AcadLink",
                        style: TextStyle(color: Colors.white, fontSize: 20),
                      ),
                      SizedBox(height: 30),

                      buildMenuItem("Dashboard", Icons.dashboard, 0, mobile),
                      buildMenuItem("Add Course", Icons.add_box, 1, mobile),
                      buildMenuItem("Add Student", Icons.person_add, 2, mobile),
                      buildMenuItem(
                        "Marksheet",
                        Icons.picture_as_pdf,
                        3,
                        mobile,
                      ),

                      buildMenuItem(
                        "Analytics",
                        Icons.bar_chart,
                        4,
                        mobile,
                      ), // ✅ NEW

                      Spacer(), // 🔥 pushes logout to bottom

                      Divider(color: Colors.white),

                      ListTile(
                        leading: Icon(Icons.logout, color: Colors.white),
                        title: Text(
                          "Logout",
                          style: TextStyle(color: Colors.white),
                        ),
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => LoginPage()),
                          );
                        },
                      ),

                      SizedBox(height: 20),
                    ],
                  ),
                ),

                // Main Content
                Expanded(child: pages[selectedIndex]),
              ],
            ),
    );
  }

  // 🔹 Menu Item Widget
  Widget buildMenuItem(String title, IconData icon, int index, bool mobile) {
    return ListTile(
      leading: Icon(icon, color: mobile ? Colors.black : Colors.white),
      title: Text(
        title,
        style: TextStyle(color: mobile ? Colors.black : Colors.white),
      ),
      selected: selectedIndex == index,
      selectedTileColor: mobile
          ? Colors.grey[300]
          : Color.fromARGB(255, 112, 226, 190),
      onTap: () {
        setState(() {
          selectedIndex = index;
        });

        if (mobile) {
          Navigator.pop(context); // close drawer
        }
      },
    );
  }
}
