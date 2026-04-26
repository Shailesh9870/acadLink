import 'package:flutter/material.dart';
import 'add_course_page.dart';
import 'add_student_page.dart';
import 'generate_marksheet_page.dart';
import '../login_page.dart';
import 'admin_analytics_page.dart';
import 'admin_dashboard_home.dart';
import '../../services/session_service.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _selectedIndex = 0;

  static const _navItems = [
    _NavItem('Dashboard', Icons.dashboard_rounded),
    _NavItem('Add Course', Icons.add_box_rounded),
    _NavItem('Add Student', Icons.person_add_rounded),
    _NavItem('Marks & Marksheet', Icons.assignment_rounded),
    _NavItem('Analytics', Icons.bar_chart_rounded),
  ];

  bool _isMobile(BuildContext context) => MediaQuery.of(context).size.width < 700;

  void _navigate(int index) {
    setState(() => _selectedIndex = index);
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  /// Shows confirmation dialog before logging out
  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A2332),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: Colors.redAccent, size: 22),
            SizedBox(width: 10),
            Text('Confirm Logout', style: TextStyle(color: Colors.white, fontSize: 17)),
          ],
        ),
        content: const Text(
          'Are you sure you want to logout?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Yes, Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await SessionService.clearSession();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
        );
      }
    }
  }

  List<Widget> get _pages => [
        AdminDashboardHome(onNavigate: _navigate),
        AddCoursePage(),
        const AddStudentPage(),
        GenerateMarksheetPage(),
        const AdminAnalyticsPage(),
      ];

  @override
  Widget build(BuildContext context) {
    final mobile = _isMobile(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      appBar: mobile ? _buildMobileAppBar() : null,
      drawer: mobile ? _buildDrawer() : null,
      body: mobile
          ? _pages[_selectedIndex]
          : Row(children: [
              _buildDesktopSidebar(),
              const VerticalDivider(width: 1, color: Colors.white10, thickness: 1),
              Expanded(child: _pages[_selectedIndex]),
            ]),
    );
  }

  AppBar _buildMobileAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF0A1628),
      iconTheme: const IconThemeData(color: Colors.white),
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF00C853), Color(0xFF1DE9B6)],
              ),
            ),
            child: const Icon(Icons.school_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          const Text(
            'AcadLink Admin',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout_rounded, color: Colors.white70),
          tooltip: 'Logout',
          onPressed: _logout,
        ),
      ],
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF0D1F35),
      child: Column(
        children: [
          _buildSidebarHeader(),
          const SizedBox(height: 16),
          ..._navItems.asMap().entries.map((e) => _navItem(e.key, e.value, false)),
          const Spacer(),
          const Divider(color: Colors.white12, indent: 16, endIndent: 16),
          _logoutTile(false),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDesktopSidebar() {
    return Container(
      width: 230,
      color: const Color(0xFF0D1F35),
      child: Column(
        children: [
          _buildSidebarHeader(),
          const SizedBox(height: 16),
          ..._navItems.asMap().entries.map((e) => _navItem(e.key, e.value, true)),
          const Spacer(),
          const Divider(color: Colors.white12, indent: 16, endIndent: 16),
          _logoutTile(true),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSidebarHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF00C853), Color(0xFF1DE9B6)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00C853).withOpacity(0.4),
                  blurRadius: 12,
                ),
              ],
            ),
            child: const Icon(Icons.school_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('AcadLink',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              Text('Admin Panel', style: TextStyle(color: Colors.white38, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _navItem(int index, _NavItem item, bool isDesktop) {
    final selected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _navigate(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF00C853).withOpacity(0.15) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: selected
                  ? Border.all(color: const Color(0xFF00C853).withOpacity(0.3))
                  : null,
            ),
            child: Row(
              children: [
                Icon(item.icon, size: 20,
                    color: selected ? const Color(0xFF00C853) : Colors.white38),
                const SizedBox(width: 12),
                Text(item.label,
                    style: TextStyle(
                      color: selected ? const Color(0xFF00C853) : Colors.white54,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 14,
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _logoutTile(bool isDesktop) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _logout,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: const Row(
              children: [
                Icon(Icons.logout_rounded, size: 20, color: Colors.redAccent),
                SizedBox(width: 12),
                Text('Logout',
                    style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w500,
                        fontSize: 14)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  const _NavItem(this.label, this.icon);
}
