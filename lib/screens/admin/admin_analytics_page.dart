import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import '../../utils/grade_helper.dart';
import 'generate_marksheet_page.dart';

class AdminAnalyticsPage extends StatefulWidget {
  const AdminAnalyticsPage({super.key});

  @override
  State<AdminAnalyticsPage> createState() => _AdminAnalyticsPageState();
}

class _AdminAnalyticsPageState extends State<AdminAnalyticsPage> {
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
    final top = await DatabaseHelper.getTopStudents(limit: 10);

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
                // Course dropdown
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
                    constraints: const BoxConstraints(maxHeight: 240),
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
        Text(label, style: TextStyle(color: value == 'delete' ? Colors.redAccent : Colors.white70, fontSize: 13)),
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
          if (mounted) _showSnack('$name promoted to Semester ${(student['semester'] as int) + 1}');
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

  void _showCoursesDialog() async {
    final courses = await DatabaseHelper.getCourses();
    if (!mounted) return;

    final courseController = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: const Color(0xFF1A2332),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Row(
            children: [
              Icon(Icons.menu_book_rounded, color: Color(0xFF00C853), size: 22),
              SizedBox(width: 10),
              Text('Courses', style: TextStyle(color: Colors.white, fontSize: 17)),
            ],
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Add course inline
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: courseController,
                        textCapitalization: TextCapitalization.characters,
                        style: const TextStyle(color: Colors.white),
                        decoration: _dialogInputDec('New Course Name', Icons.add_box_outlined),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00C853),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () async {
                        final name = courseController.text.trim().toUpperCase();
                        if (name.isEmpty) return;
                        await DatabaseHelper.addCourse(name);
                        courseController.clear();
                        final updated = await DatabaseHelper.getCourses();
                        setS(() => courses
                          ..clear()
                          ..addAll(updated));
                      },
                      child: const Icon(Icons.add, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(color: Colors.white12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: courses.length,
                    itemBuilder: (_, i) {
                      final c = courses[i];
                      final name = c['course_name'] as String;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFF00C853).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.menu_book_rounded, color: Color(0xFF00C853), size: 18),
                        ),
                        title: Text(name, style: const TextStyle(color: Colors.white, fontSize: 14)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                          onPressed: () async {
                            final ok = await DatabaseHelper.deleteCourse(name);
                            if (!ok) {
                              if (ctx.mounted) {
                                ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                                  content: Text('Cannot delete: students are enrolled in this course.'),
                                  backgroundColor: Colors.redAccent,
                                ));
                              }
                            } else {
                              final updated = await DatabaseHelper.getCourses();
                              setS(() => courses
                                ..clear()
                                ..addAll(updated));
                            }
                          },
                        ),
                      );
                    },
                  ),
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
    courseController.dispose();
    await _load();
  }

  void _showSubjectsDialog() async {
    final courses = await DatabaseHelper.getCourses();
    if (!mounted) return;

    String? selectedCourse;
    int? selectedSemester;
    List<Map<String, dynamic>> semesters = [];
    List<Map<String, dynamic>> subjects = [];
    final subjectController = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: const Color(0xFF1A2332),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Row(
            children: [
              Icon(Icons.subject_rounded, color: Color(0xFFFF6F00), size: 22),
              SizedBox(width: 10),
              Text('Subjects', style: TextStyle(color: Colors.white, fontSize: 17)),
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
                    subjects = [];
                    if (v != null) {
                      final s = await DatabaseHelper.getSemesters(v);
                      setS(() => semesters = s);
                    }
                  },
                ),
                const SizedBox(height: 10),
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
                      final sub = await DatabaseHelper.getSubjectsBySemester(selectedCourse!, v);
                      setS(() => subjects = sub);
                    }
                  },
                ),
                if (selectedSemester != null) ...[
                  const SizedBox(height: 12),
                  // Add subject row
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: subjectController,
                          style: const TextStyle(color: Colors.white),
                          decoration: _dialogInputDec('New Subject', Icons.add_outlined),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF6F00),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () async {
                          final name = subjectController.text.trim();
                          if (name.isEmpty || selectedCourse == null || selectedSemester == null) return;
                          await DatabaseHelper.addSubject(selectedCourse!, selectedSemester!, name);
                          subjectController.clear();
                          final updated = await DatabaseHelper.getSubjectsBySemester(
                              selectedCourse!, selectedSemester!);
                          setS(() => subjects = updated);
                        },
                        child: const Icon(Icons.add, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(color: Colors.white12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: subjects.length,
                      itemBuilder: (_, i) {
                        final sub = subjects[i];
                        final subName = sub['subject_name'] as String;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.book_outlined, color: Color(0xFFFF6F00), size: 18),
                          title: Text(subName, style: const TextStyle(color: Colors.white, fontSize: 13)),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18),
                            onPressed: () async {
                              await DatabaseHelper.deleteSubject(
                                  selectedCourse!, selectedSemester!, subName);
                              final updated = await DatabaseHelper.getSubjectsBySemester(
                                  selectedCourse!, selectedSemester!);
                              setS(() => subjects = updated);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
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
    subjectController.dispose();
    await _load();
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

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

  // ── Build ────────────────────────────────────────────────────────────────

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
                  _header(),
                  const SizedBox(height: 20),
                  _statsRow(),
                  const SizedBox(height: 20),
                  if (_pass + _fail > 0) ...[
                    _resultCard(),
                    const SizedBox(height: 20),
                  ],
                  if (_byCourse.isNotEmpty) ...[
                    _byCourseCard(),
                    const SizedBox(height: 20),
                  ],
                  if (_topStudents.isNotEmpty) ...[
                    _topStudentsCard(),
                    const SizedBox(height: 20),
                  ],
                  if (_pass + _fail == 0 && _topStudents.isEmpty) _emptyState(),
                ],
              ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF00C853).withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.analytics_rounded, color: Color(0xFF00C853), size: 26),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Analytics', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              Text('Tap cards to manage • Pull to refresh',
                  style: TextStyle(color: Colors.white38, fontSize: 12)),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: Colors.white54),
          onPressed: _load,
        ),
      ],
    );
  }

  Widget _statsRow() {
    return Row(children: [
      _statCard('Students', _students, Icons.people_alt_rounded,
          const Color(0xFF3F51B5), _showStudentsDialog),
      const SizedBox(width: 12),
      _statCard('Courses', _courses, Icons.menu_book_rounded,
          const Color(0xFF00C853), _showCoursesDialog),
      const SizedBox(width: 12),
      _statCard('Subjects', _subjects, Icons.subject_rounded,
          const Color(0xFFFF6F00), _showSubjectsDialog),
    ]);
  }

  Widget _statCard(String label, int value, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.18), color.withOpacity(0.06)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: color, size: 24),
                  Icon(Icons.chevron_right_rounded, color: color.withOpacity(0.5), size: 18),
                ],
              ),
              const SizedBox(height: 12),
              Text('$value', style: TextStyle(color: color, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(height: 4),
              Text('Tap to manage', style: TextStyle(color: color.withOpacity(0.5), fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultCard() {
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
          Row(
            children: [
              const Text('Result Overview',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('$total students',
                    style: const TextStyle(color: Colors.white54, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('Pass threshold: ≥40% overall. Pass + Fail = Total students.',
              style: const TextStyle(color: Colors.white38, fontSize: 11)),
          const SizedBox(height: 18),
          _resultBar('Passed', _pass, total, const Color(0xFF00C853), Icons.check_circle_rounded),
          const SizedBox(height: 12),
          _resultBar('Failed', _fail, total, Colors.redAccent, Icons.cancel_rounded),
        ],
      ),
    );
  }

  Widget _resultBar(String label, int value, int total, Color color, IconData icon) {
    final pct = total == 0 ? 0.0 : value / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
            const Spacer(),
            Text('$value  (${(pct * 100).toStringAsFixed(1)}%)',
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 10,
            backgroundColor: Colors.white.withOpacity(0.08),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _byCourseCard() {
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
          const Text('Enrollment by Course',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          ..._byCourse.entries.map((e) {
            final pct = _students == 0 ? 0.0 : e.value / _students;
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(e.key,
                          style: const TextStyle(color: Colors.white70, fontSize: 14))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3F51B5).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('${e.value} students',
                            style: const TextStyle(color: Color(0xFF7986CB), fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct,
                      minHeight: 7,
                      backgroundColor: Colors.white.withOpacity(0.08),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3F51B5)),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _topStudentsCard() {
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
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ..._topStudents.asMap().entries.map((entry) {
            final i = entry.key;
            final s = entry.value;
            final avg = (s['avg_marks'] as num? ?? 0).toDouble();
            final grade = GradeHelper.getGrade(avg);
            final color = GradeHelper.gradeColor(grade);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == 0 ? const Color(0xFFFFD700).withOpacity(0.2)
                          : i == 1 ? const Color(0xFFC0C0C0).withOpacity(0.2)
                          : i == 2 ? const Color(0xFFCD7F32).withOpacity(0.2)
                          : Colors.white10,
                      border: Border.all(
                        color: i == 0 ? const Color(0xFFFFD700)
                            : i == 1 ? const Color(0xFFC0C0C0)
                            : i == 2 ? const Color(0xFFCD7F32)
                            : Colors.white24,
                      ),
                    ),
                    child: Center(child: Text('${i + 1}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s['name'] as String? ?? '—',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        Text('${s['course'] ?? ''}  •  Roll ${s['roll_no'] ?? ''}',
                            style: const TextStyle(color: Colors.white38, fontSize: 11)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(grade,
                            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                      const SizedBox(height: 2),
                      Text('${avg.toStringAsFixed(1)}%',
                          style: const TextStyle(color: Colors.white38, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          children: [
            Icon(Icons.analytics_outlined, size: 64, color: Colors.white.withOpacity(0.15)),
            const SizedBox(height: 16),
            const Text('No analytics data yet',
                style: TextStyle(color: Colors.white38, fontSize: 16)),
            const SizedBox(height: 8),
            const Text('Add students and enter marks to see analytics.',
                style: TextStyle(color: Colors.white24, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
