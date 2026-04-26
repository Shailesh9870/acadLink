import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import 'generate_marksheet_page.dart';

/// The welcome home tab of the Admin panel — shows live stats and quick actions.
class AdminDashboardHome extends StatefulWidget {
  final void Function(int index) onNavigate;

  const AdminDashboardHome({super.key, required this.onNavigate});

  @override
  State<AdminDashboardHome> createState() => _AdminDashboardHomeState();
}

class _AdminDashboardHomeState extends State<AdminDashboardHome> {
  int _students = 0;
  int _courses = 0;
  int _subjects = 0;
  int _pass = 0;
  int _fail = 0;
  Map<String, int> _byCourse = {};
  List<Map<String, dynamic>> _topStudents = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final s = await DatabaseHelper.getStudentCount();
    final c = await DatabaseHelper.getCourseCount();
    final sub = await DatabaseHelper.getSubjectCount();
    final result = await DatabaseHelper.getResultStats();
    final byCourse = await DatabaseHelper.getStudentsByCourse();
    final top = await DatabaseHelper.getTopStudents(limit: 5);

    setState(() {
      _students = s;
      _courses = c;
      _subjects = sub;
      _pass = result['pass']!;
      _fail = result['fail']!;
      _byCourse = byCourse;
      _topStudents = top;
      _loading = false;
    });
  }

  // ── Interactive dialogs ──────────────────────────────────────────────────

  void _showStudentsDialog() async {
    final courses = await DatabaseHelper.getCourses();
    if (!mounted) return;

    String? selectedCourse;
    int? selectedSemester;
    List<Map<String, dynamic>> semesters = [];
    List<Map<String, dynamic>> students = [];

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: const Color(0xFF1A2332),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Row(
            children: [
              Icon(Icons.people_alt_rounded, color: Color(0xFF3F51B5), size: 22),
              SizedBox(width: 10),
              Text('Students', style: TextStyle(color: Colors.white, fontSize: 17)),
            ],
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedCourse,
                  dropdownColor: const Color(0xFF1A2332),
                  decoration: _dialogInputDec('Course', Icons.school_outlined),
                  items: courses.map((c) => DropdownMenuItem<String>(
                    value: c['course_name'] as String,
                    child: Text(c['course_name'] as String,
                        style: const TextStyle(color: Colors.white)),
                  )).toList(),
                  onChanged: (v) async {
                    selectedCourse = v;
                    selectedSemester = null;
                    students = [];
                    if (v != null) {
                      final s = await DatabaseHelper.getSemesters(v);
                      setS(() => semesters = s);
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: selectedSemester,
                  dropdownColor: const Color(0xFF1A2332),
                  decoration: _dialogInputDec('Semester', Icons.calendar_today_outlined),
                  items: semesters.map((s) => DropdownMenuItem<int>(
                    value: s['semester_number'] as int,
                    child: Text('Semester ${s['semester_number']}',
                        style: const TextStyle(color: Colors.white)),
                  )).toList(),
                  onChanged: (v) async {
                    selectedSemester = v;
                    if (selectedCourse != null && v != null) {
                      final sts = await DatabaseHelper.getStudentsByCourseAndSemester(
                          selectedCourse!, v);
                      setS(() => students = sts);
                    }
                  },
                ),
                if (students.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: students.length,
                      itemBuilder: (_, i) {
                        final s = students[i];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            radius: 18,
                            backgroundColor: const Color(0xFF3F51B5).withOpacity(0.2),
                            child: Text(
                              (s['name'] as String? ?? '?')[0].toUpperCase(),
                              style: const TextStyle(color: Color(0xFF7986CB), fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(s['name'] as String? ?? '—',
                              style: const TextStyle(color: Colors.white, fontSize: 14)),
                          subtitle: Text('Roll: ${s['roll_no']}  •  Sem ${s['semester']}',
                              style: const TextStyle(color: Colors.white38, fontSize: 11)),
                          trailing: PopupMenuButton<String>(
                            color: const Color(0xFF1A2332),
                            icon: const Icon(Icons.more_vert, color: Colors.white38, size: 18),
                            onSelected: (action) {
                              Navigator.pop(ctx);
                              _handleStudentAction(action, s);
                            },
                            itemBuilder: (_) => [
                              _menuItem('promote', Icons.arrow_upward_rounded, 'Promote Semester'),
                              _menuItem('marksheet', Icons.picture_as_pdf_rounded, 'Generate Marksheet'),
                              _menuItem('delete', Icons.delete_outline_rounded, 'Delete Student'),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ] else if (selectedSemester != null)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Text('No students found for this selection.',
                        style: TextStyle(color: Colors.white38, fontSize: 13)),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close', style: TextStyle(color: Colors.white54))),
          ],
        ),
      ),
    );
    await _load();
  }

  PopupMenuItem<String> _menuItem(String value, IconData icon, String label) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(children: [
        Icon(icon, size: 16, color: value == 'delete' ? Colors.redAccent : Colors.white70),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(
            color: value == 'delete' ? Colors.redAccent : Colors.white70, fontSize: 13)),
      ]),
    );
  }

  void _handleStudentAction(String action, Map<String, dynamic> student) async {
    final rollNo = student['roll_no'] as String;
    final name = student['name'] as String? ?? rollNo;
    switch (action) {
      case 'promote':
        final confirm = await _confirmDialog('Promote $name?',
            'This will move them to Semester ${(student['semester'] as int) + 1}.');
        if (confirm == true) {
          await DatabaseHelper.promoteStudent(rollNo);
          if (mounted) _showSnack('$name promoted');
          await _load();
        }
        break;
      case 'marksheet':
        if (mounted) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => Scaffold(
                backgroundColor: const Color(0xFF0A1628),
                appBar: AppBar(
                  title: const Text('Generate Marksheet'),
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  iconTheme: const IconThemeData(color: Colors.white),
                  titleTextStyle: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                body: GenerateMarksheetPage(prefillRollNo: rollNo),
              )));
        }
        break;
      case 'delete':
        final confirm = await _confirmDialog('Delete $name?',
            'This will permanently delete the student and all their marks.');
        if (confirm == true) {
          await DatabaseHelper.deleteStudent(rollNo);
          if (mounted) _showSnack('$name deleted');
          await _load();
        }
        break;
    }
  }

  InputDecoration _dialogInputDec(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white54, fontSize: 13),
      prefixIcon: Icon(icon, color: Colors.white38, size: 18),
      filled: true,
      fillColor: Colors.white.withOpacity(0.07),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF00C853), width: 1.5)),
    );
  }

  Future<bool?> _confirmDialog(String title, String message) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A2332),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
        content: Text(message, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel', style: TextStyle(color: Colors.white38))),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
              child: const Text('Confirm')),
        ],
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: const Color(0xFF00C853),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        onRefresh: _load,
        color: const Color(0xFF00C853),
        backgroundColor: const Color(0xFF1A2332),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: _loading
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: CircularProgressIndicator(color: Color(0xFF00C853)),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildStatsRow(),
                  const SizedBox(height: 20),
                  if (_pass + _fail > 0) ...[
                    _buildResultCard(),
                    const SizedBox(height: 20),
                  ],
                  if (_byCourse.isNotEmpty) ...[
                    _buildByCourseCard(),
                    const SizedBox(height: 20),
                  ],
                  if (_topStudents.isNotEmpty) ...[
                    _buildTopStudentsCard(),
                    const SizedBox(height: 20),
                  ],
                  _buildQuickActions(),
                  const SizedBox(height: 20),
                ],
              ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00C853), Color(0xFF1DE9B6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00C853).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.school_rounded, color: Colors.white, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Welcome, Admin!',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                Text(
                  'AcadLink ERP  •  ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _load,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(children: [
      _statCard('Students', _students, Icons.people_alt_rounded,
          const Color(0xFF3F51B5), _showStudentsDialog),
      const SizedBox(width: 12),
      _statCard('Courses', _courses, Icons.menu_book_rounded,
          const Color(0xFF00C853), () => widget.onNavigate(1)),
      const SizedBox(width: 12),
      _statCard('Subjects', _subjects, Icons.subject_rounded,
          const Color(0xFFFF6F00), () => widget.onNavigate(4)),
    ]);
  }

  Widget _statCard(String label, int value, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: color, size: 24),
                  Icon(Icons.touch_app_rounded, color: color.withOpacity(0.4), size: 16),
                ],
              ),
              const SizedBox(height: 12),
              Text('$value', style: TextStyle(color: color, fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final total = _pass + _fail;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Result Overview',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 4),
          Text('Based on $total students with recorded marks. Pass ≥ 40%.',
              style: const TextStyle(color: Colors.white38, fontSize: 11)),
          const SizedBox(height: 16),
          _resultBar('Pass', _pass, total, const Color(0xFF00C853)),
          const SizedBox(height: 10),
          _resultBar('Fail', _fail, total, Colors.redAccent),
        ],
      ),
    );
  }

  Widget _resultBar(String label, int value, int total, Color color) {
    final pct = total == 0 ? 0.0 : value / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
            Text('$value  (${(pct * 100).toStringAsFixed(1)}%)',
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 8,
            backgroundColor: Colors.white.withOpacity(0.08),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildByCourseCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Students by Course',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 14),
          ..._byCourse.entries.map((e) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: Color(0xFF00C853)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(e.key,
                      style: const TextStyle(color: Colors.white70, fontSize: 14))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00C853).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('${e.value} ${e.value == 1 ? "student" : "students"}',
                        style: const TextStyle(
                            color: Color(0xFF00C853), fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTopStudentsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Top Performers',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 14),
          ..._topStudents.asMap().entries.map((entry) {
            final i = entry.key;
            final s = entry.value;
            final avg = (s['avg_marks'] as num?)?.toStringAsFixed(1) ?? '—';
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: i == 0 ? const Color(0xFFFFD700)
                        : i == 1 ? const Color(0xFFC0C0C0)
                        : i == 2 ? const Color(0xFFCD7F32)
                        : Colors.white12,
                    child: Text('${i + 1}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s['name'] as String? ?? '—',
                            style: const TextStyle(color: Colors.white, fontSize: 14)),
                        Text('${s['course'] ?? ''}  •  Roll ${s['roll_no'] ?? ''}',
                            style: const TextStyle(color: Colors.white38, fontSize: 11)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1DE9B6).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('$avg%',
                        style: const TextStyle(
                            color: Color(0xFF1DE9B6), fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quick Actions',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 14),
        Row(children: [
          _quickAction('Add Course', Icons.add_box_rounded, const Color(0xFF3F51B5),
              () => widget.onNavigate(1)),
          const SizedBox(width: 12),
          _quickAction('Add Student', Icons.person_add_rounded, const Color(0xFF00C853),
              () => widget.onNavigate(2)),
          const SizedBox(width: 12),
          _quickAction('Marks Entry', Icons.edit_note_rounded, const Color(0xFFFF6F00),
              () => widget.onNavigate(3)),
        ]),
      ],
    );
  }

  Widget _quickAction(String label, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
