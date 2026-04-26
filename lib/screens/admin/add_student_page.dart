import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../database/database_helper.dart';
import '../../utils/hash_helper.dart';
import 'generate_marksheet_page.dart';

class AddStudentPage extends StatefulWidget {
  const AddStudentPage({super.key});

  @override
  State<AddStudentPage> createState() => _AddStudentPageState();
}

class _AddStudentPageState extends State<AddStudentPage>
    with SingleTickerProviderStateMixin {
  // ── Form controllers ──────────────────────────────────────────────────────
  final _rollCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _fatherCtrl = TextEditingController();
  final _motherCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _passCtrl = TextEditingController(text: '1234');

  List<Map<String, dynamic>> _courses = [];
  List<Map<String, dynamic>> _semesters = [];
  List<Map<String, dynamic>> _students = [];

  String? _selectedCourse;
  int? _selectedSemester;
  bool _isSaving = false;
  bool _obscurePass = true;

  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _rollCtrl.dispose();
    _nameCtrl.dispose();
    _fatherCtrl.dispose();
    _motherCtrl.dispose();
    _mobileCtrl.dispose();
    _passCtrl.dispose();
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final courses = await DatabaseHelper.getCourses();
    final students = await DatabaseHelper.getAllStudents();
    setState(() {
      _courses = courses;
      _students = students;
    });
  }

  Future<void> _onCourseChanged(String? course) async {
    setState(() {
      _selectedCourse = course;
      _selectedSemester = null;
      _semesters = [];
    });
    if (course == null) return;
    final sems = await DatabaseHelper.getSemesters(course);
    setState(() => _semesters = sems);
  }

  // ── Smart Student Detection ───────────────────────────────────────────────

  /// Check if roll number already exists and show action dialog if it does
  Future<bool> _checkDuplicateRollNo(String rollNo) async {
    final existing = await DatabaseHelper.getStudent(rollNo);
    if (existing == null) return false;

    if (!mounted) return true;

    await showDialog(
      context: context,
      builder: (_) => _DuplicateStudentDialog(
        student: existing,
        onDismiss: () => Navigator.pop(context),
        onPromote: () async {
          Navigator.pop(context);
          final confirm = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              backgroundColor: const Color(0xFF1A2332),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Confirm Promotion',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
              content: Text(
                  'Promote ${existing['name']} to Semester ${(existing['semester'] as int) + 1}?',
                  style: const TextStyle(color: Colors.white70, fontSize: 14)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel', style: TextStyle(color: Colors.white38))),
                ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00C853), foregroundColor: Colors.white),
                    child: const Text('Promote')),
              ],
            ),
          );
          if (confirm == true) {
            await DatabaseHelper.promoteStudent(rollNo);
            if (mounted) _showMsg('${existing['name']} promoted to Semester ${(existing['semester'] as int) + 1}!');
          }
        },
        onMarksheet: () {
          Navigator.pop(context);
          Navigator.push(context, MaterialPageRoute(
              builder: (_) => Scaffold(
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
        },
        onDelete: () async {
          Navigator.pop(context);
          final confirm = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              backgroundColor: const Color(0xFF1A2332),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Delete Student?',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
              content: Text(
                  'This will permanently remove ${existing['name']} and all their marks.',
                  style: const TextStyle(color: Colors.white70, fontSize: 14)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel', style: TextStyle(color: Colors.white38))),
                ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                    child: const Text('Delete')),
              ],
            ),
          );
          if (confirm == true) {
            await DatabaseHelper.deleteStudent(rollNo);
            if (mounted) _showMsg('${existing['name']} deleted.');
            await _loadData();
          }
        },
      ),
    );
    return true;
  }

  Future<void> _save() async {
    final rollRaw = _rollCtrl.text.trim();

    if (rollRaw.isEmpty) {
      _showMsg('Enter a roll number', isError: true);
      return;
    }

    // Validate alphanumeric (letters and digits only)
    final alphanumericRegex = RegExp(r'^[a-zA-Z0-9]+$');
    if (!alphanumericRegex.hasMatch(rollRaw)) {
      _showMsg('Roll number must be alphanumeric (letters & digits only)', isError: true);
      return;
    }

    if (_nameCtrl.text.trim().isEmpty) {
      _showMsg('Name is required', isError: true);
      return;
    }
    if (_selectedCourse == null) {
      _showMsg('Select a course', isError: true);
      return;
    }
    if (_selectedSemester == null) {
      _showMsg('Select a semester', isError: true);
      return;
    }
    if (_passCtrl.text.length < 4) {
      _showMsg('Password must be at least 4 characters', isError: true);
      return;
    }

    // Validate password must be alphanumeric
    if (!alphanumericRegex.hasMatch(_passCtrl.text)) {
      _showMsg('Password must be alphanumeric (letters & digits only)', isError: true);
      return;
    }

    // Smart duplicate detection
    final isDuplicate = await _checkDuplicateRollNo(rollRaw);
    if (isDuplicate) return;

    setState(() => _isSaving = true);

    try {
      await DatabaseHelper.addStudent(
        rollNo: rollRaw,
        name: _nameCtrl.text.trim(),
        course: _selectedCourse!,
        semester: _selectedSemester!,
        password: HashHelper.hashPassword(_passCtrl.text),
        fatherName: _fatherCtrl.text.trim(),
        motherName: _motherCtrl.text.trim(),
        mobileNumber: _mobileCtrl.text.trim(),
      );

      _rollCtrl.clear();
      _nameCtrl.clear();
      _fatherCtrl.clear();
      _motherCtrl.clear();
      _mobileCtrl.clear();
      _passCtrl.text = '1234';
      setState(() {
        _selectedCourse = null;
        _selectedSemester = null;
        _semesters = [];
      });

      await _loadData();
      _showMsg('Student added successfully!');
    } catch (e) {
      _showMsg('Failed to add student: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteStudent(String rollNo, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A2332),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Student?', style: TextStyle(color: Colors.white, fontSize: 16)),
        content: Text('Are you sure you want to delete "$name"?\nThis will also delete all their marks.',
            style: const TextStyle(color: Colors.white70, fontSize: 14)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true) {
      await DatabaseHelper.deleteStudent(rollNo);
      await _loadData();
      if (mounted) _showMsg('Student "$name" deleted.');
    }
  }

  void _showMsg(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red.shade700 : const Color(0xFF00C853),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      body: Column(
        children: [
          _buildHeader(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [_buildAddTab(), _buildListTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D2137), Color(0xFF0A2818)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00C853), Color(0xFF1DE9B6)],
                  ),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF00C853).withOpacity(0.35), blurRadius: 14)
                  ],
                ),
                child: const Icon(Icons.person_add_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Student Management',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('Add students • Alphanumeric roll supported',
                        style: TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF00C853).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('${_students.length} Total',
                    style: const TextStyle(color: Color(0xFF00C853), fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: const Color(0xFF0D2137),
      child: TabBar(
        controller: _tabCtrl,
        indicatorColor: const Color(0xFF00C853),
        indicatorWeight: 3,
        labelColor: const Color(0xFF00C853),
        unselectedLabelColor: Colors.white38,
        tabs: const [
          Tab(icon: Icon(Icons.person_add_outlined, size: 20), text: 'Add Student'),
          Tab(icon: Icon(Icons.list_alt_rounded, size: 20), text: 'All Students'),
        ],
      ),
    );
  }

  // ── Add Tab ───────────────────────────────────────────────────────────────

  Widget _buildAddTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionCard(
            title: 'ENROLLMENT INFO',
            icon: Icons.school_outlined,
            children: [
              // Roll Number — alphanumeric
              _field(
                controller: _rollCtrl,
                label: 'Roll Number (e.g. 101, U2351037)',
                icon: Icons.badge_outlined,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                ],
              ),
              const SizedBox(height: 14),
              // Name
              _field(
                controller: _nameCtrl,
                label: 'Full Name',
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 14),
              // Course dropdown
              DropdownButtonFormField<String>(
                value: _selectedCourse,
                dropdownColor: const Color(0xFF1A2332),
                decoration: _inputDec('Course', Icons.school_outlined),
                style: const TextStyle(color: Colors.white),
                items: _courses.map((c) => DropdownMenuItem<String>(
                  value: c['course_name'] as String,
                  child: Text(c['course_name'] as String),
                )).toList(),
                onChanged: _onCourseChanged,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<int>(
                value: _selectedSemester,
                dropdownColor: const Color(0xFF1A2332),
                decoration: _inputDec('Semester', Icons.calendar_today_outlined),
                style: const TextStyle(color: Colors.white),
                items: _semesters.map((s) => DropdownMenuItem<int>(
                  value: s['semester_number'] as int,
                  child: Text('Semester ${s['semester_number']}'),
                )).toList(),
                onChanged: (v) => setState(() => _selectedSemester = v),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _sectionCard(
            title: 'PERSONAL DETAILS',
            icon: Icons.family_restroom_outlined,
            children: [
              _field(controller: _fatherCtrl, label: "Father's Name", icon: Icons.person_outline),
              const SizedBox(height: 14),
              _field(controller: _motherCtrl, label: "Mother's Name", icon: Icons.person_outline),
              const SizedBox(height: 14),
              _field(
                controller: _mobileCtrl,
                label: 'Mobile Number',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ],
          ),
          const SizedBox(height: 16),
          _sectionCard(
            title: 'ACCOUNT SECURITY',
            icon: Icons.lock_outline_rounded,
            children: [
              TextField(
                controller: _passCtrl,
                obscureText: _obscurePass,
                style: const TextStyle(color: Colors.white),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                ],
                decoration: _inputDec('Password (alphanumeric)', Icons.lock_outline_rounded).copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: Colors.white38, size: 20,
                    ),
                    onPressed: () => setState(() => _obscurePass = !_obscurePass),
                  ),
                  helperText: 'Alphanumeric • min 4 chars',
                  helperStyle: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Icon(Icons.person_add_rounded),
              label: Text(_isSaving ? 'Saving…' : 'Add Student'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C853),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ── List Tab ──────────────────────────────────────────────────────────────

  Widget _buildListTab() {
    if (_students.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.white.withOpacity(0.15)),
            const SizedBox(height: 16),
            const Text('No students yet', style: TextStyle(color: Colors.white38, fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _students.length,
      itemBuilder: (_, i) {
        final s = _students[i];
        final name = s['name'] as String? ?? '—';
        final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
        final rollNo = s['roll_no'] as String? ?? '—';
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              radius: 22,
              backgroundColor: const Color(0xFF3F51B5).withOpacity(0.2),
              child: Text(initial,
                  style: const TextStyle(color: Color(0xFF7986CB), fontWeight: FontWeight.bold, fontSize: 18)),
            ),
            title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            subtitle: Text(
              'Roll: $rollNo  •  ${s['course']}  •  Sem ${s['semester']}',
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
              onPressed: () => _deleteStudent(rollNo, name),
            ),
          ),
        );
      },
    );
  }

  // ── Field helpers ─────────────────────────────────────────────────────────

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: const Color(0xFF00C853)),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: const TextStyle(color: Colors.white),
      decoration: _inputDec(label, icon),
    );
  }

  InputDecoration _inputDec(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white54, fontSize: 13),
      prefixIcon: Icon(icon, color: Colors.white38, size: 18),
      filled: true,
      fillColor: Colors.white.withOpacity(0.06),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF00C853), width: 1.5)),
    );
  }
}

// ── Duplicate Detection Dialog ───────────────────────────────────────────────

class _DuplicateStudentDialog extends StatelessWidget {
  final Map<String, dynamic> student;
  final VoidCallback onDismiss;
  final VoidCallback onPromote;
  final VoidCallback onMarksheet;
  final VoidCallback onDelete;

  const _DuplicateStudentDialog({
    required this.student,
    required this.onDismiss,
    required this.onPromote,
    required this.onMarksheet,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final name = student['name'] as String? ?? '—';
    final rollNo = student['roll_no'] as String? ?? '—';

    return AlertDialog(
      backgroundColor: const Color(0xFF1A2332),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orangeAccent.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.person_search_rounded, color: Colors.orangeAccent, size: 22),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('Student Found', style: TextStyle(color: Colors.white, fontSize: 16)),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              children: [
                _infoRow(Icons.badge_outlined, 'Roll No', rollNo),
                const Divider(height: 12, color: Colors.white12),
                _infoRow(Icons.person_outline, 'Name', name),
                const Divider(height: 12, color: Colors.white12),
                _infoRow(Icons.school_outlined, 'Course', student['course'] as String? ?? '—'),
                const Divider(height: 12, color: Colors.white12),
                _infoRow(Icons.calendar_today_outlined, 'Semester', 'Semester ${student['semester']}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('A student with this roll number already exists. What would you like to do?',
              style: TextStyle(color: Colors.white54, fontSize: 12)),
        ],
      ),
      actionsAlignment: MainAxisAlignment.start,
      actions: [
        // Promote
        _actionBtn(
          icon: Icons.arrow_upward_rounded,
          label: 'Promote',
          color: const Color(0xFF00C853),
          onTap: onPromote,
        ),
        // Marksheet
        _actionBtn(
          icon: Icons.picture_as_pdf_rounded,
          label: 'Marksheet',
          color: const Color(0xFF3F51B5),
          onTap: onMarksheet,
        ),
        // Delete
        _actionBtn(
          icon: Icons.delete_outline_rounded,
          label: 'Delete',
          color: Colors.redAccent,
          onTap: onDelete,
        ),
        // Dismiss
        TextButton(
          onPressed: onDismiss,
          child: const Text('Cancel', style: TextStyle(color: Colors.white38)),
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF00C853)),
        const SizedBox(width: 8),
        Text('$label:', style: const TextStyle(color: Colors.white38, fontSize: 12)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(value,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 14),
        label: Text(label, style: const TextStyle(fontSize: 12)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.15),
          foregroundColor: color,
          elevation: 0,
          side: BorderSide(color: color.withOpacity(0.25)),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
