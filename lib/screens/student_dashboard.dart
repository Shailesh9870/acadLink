import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../database/database_helper.dart';
import '../services/session_service.dart';
import '../utils/grade_helper.dart';
import '../widgets/change_password_dialog.dart';
import 'edit_profile_page.dart';
import 'login_page.dart';
import 'admin/marksheet_view.dart';

class StudentDashboard extends StatefulWidget {
  final String rollNo;  // alphanumeric now

  const StudentDashboard({super.key, required this.rollNo});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard>
    with TickerProviderStateMixin {
  Map<String, dynamic>? _student;
  List<Map<String, dynamic>> _semesters = [];
  List<Map<String, dynamic>> _marks = [];
  List<Map<String, dynamic>> _subjects = [];
  int? _selectedSemester;

  bool _isLoading = true;
  bool _marksLoading = false;

  late TabController _tabCtrl;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim =
        CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _loadStudent();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  // ─── Data loading ─────────────────────────────────────────────────────────

  Future<void> _loadStudent() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.getStudent(widget.rollNo);
    if (data != null) {
      final sems = await DatabaseHelper.getSemesters(data['course'] as String);
      setState(() {
        _student = data;
        _semesters = sems;
        _isLoading = false;
        // Default to student's enrolled semester if available
        final enrolled = data['semester'] as int;
        _selectedSemester = sems.any(
                (s) => s['semester_number'] == enrolled)
            ? enrolled
            : (sems.isNotEmpty
                ? sems.first['semester_number'] as int
                : null);
      });
      _fadeCtrl.forward();
      if (_selectedSemester != null) {
        await _loadMarks(_selectedSemester!);
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMarks(int semester) async {
    if (_student == null) return;
    setState(() => _marksLoading = true);
    final marks = await DatabaseHelper.getMarksForSemester(
      _student!['id'] as int,
      _student!['course'] as String,
      semester,
    );
    final subjects = await DatabaseHelper.getSubjectsBySemester(
      _student!['course'] as String,
      semester,
    );
    setState(() {
      _marks = marks;
      _subjects = subjects;
      _marksLoading = false;
    });
  }

  Future<void> _onSemesterChanged(int? sem) async {
    if (sem == null) return;
    setState(() => _selectedSemester = sem);
    await _loadMarks(sem);
  }

  // ─── Computed properties ──────────────────────────────────────────────────

  int get _totalMarks =>
      _marks.fold(0, (sum, m) => sum + (m['marks'] as int));

  int get _maxMarks => _subjects.length * 100;

  double get _percentage =>
      _maxMarks == 0 ? 0.0 : (_totalMarks / _maxMarks * 100);

  String get _grade => GradeHelper.getGrade(_percentage);

  bool get _hasPassed => _percentage >= 40 && _marks.length == _subjects.length
      && _marks.every((m) => (m['marks'] as int) >= 40);

  String _subjectGrade(int marks) => GradeHelper.getGrade(marks);

  Color _gradeColor(int marks) => GradeHelper.marksColor(marks);

  // ─── Actions ──────────────────────────────────────────────────────────────

  Future<void> _logout() async {
    await SessionService.clearSession();
    if (mounted) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const LoginPage()));
    }
  }

  Future<void> _openEditProfile() async {
    if (_student == null) return;
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditProfilePage(student: _student!)),
    );
    if (updated == true) {
      await _loadStudent();
      if (mounted) _showMsg('Profile updated successfully!');
    }
  }

  Future<void> _openChangePassword() async {
    if (_student == null) return;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ChangePasswordDialog(
        rollNo: widget.rollNo,
        currentHashedPassword: _student!['password'] as String,
      ),
    );
    if (result == true && mounted) {
      _showMsg('Password changed successfully!');
      await _loadStudent(); // refresh hashed password in memory
    }
  }

  void _generateMarksheet() {
    if (_student == null || _marks.isEmpty || _selectedSemester == null) {
      _showMsg('No marks available for this semester', isError: true);
      return;
    }

    final subjectMarks = <Map<String, dynamic>>[];
    for (final sub in _subjects) {
      final subName = sub['subject_name'] as String;
      final mark = _marks.firstWhere(
        (m) => m['subject'] == subName,
        orElse: () => {'marks': 0},
      );
      final m = mark['marks'] as int;
      subjectMarks.add({
        'subject': subName,
        'marks': m,
        'grade': GradeHelper.getGrade(m),
      });
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MarksheetView(
          name: _student!['name'] as String,
          rollNo: _student!['roll_no'] as String,
          course: _student!['course'] as String,
          semester: _selectedSemester!,
          subjectMarks: subjectMarks,
          totalMarks: _totalMarks,
          maxMarks: _maxMarks,
          percentage: _percentage.round(),
          overallGrade: _grade,
        ),
      ),
    );
  }

  void _showMsg(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor:
          isError ? Colors.red.shade700 : const Color(0xFF00C853),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF0A1628),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00C853), Color(0xFF1DE9B6)],
                  ),
                ),
                child: const Icon(Icons.school_rounded,
                    color: Colors.white, size: 30),
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(color: Color(0xFF00C853)),
            ],
          ),
        ),
      );
    }

    if (_student == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF0A1628),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  size: 60, color: Colors.redAccent),
              const SizedBox(height: 16),
              const Text('Student not found',
                  style: TextStyle(color: Colors.white, fontSize: 18)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _logout,
                child: const Text('Go to Login'),
              ),
            ],
          ),
        ),
      );
    }

    return FadeTransition(
      opacity: _fadeAnim,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A1628),
        body: Column(
          children: [
            _buildHeader(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _buildProfileTab(),
                  _buildAcademicsTab(),
                  _buildMarksheetTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Header ───────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    final name = _student!['name'] as String? ?? 'Student';
    final initials = name.split(' ').take(2).map((w) => w[0]).join();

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
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 46,
                height: 46,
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
                child: Center(
                  child: Text(
                    initials.toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${_student!['course']}  •  Sem ${_student!['semester']}  •  Roll ${_student!['roll_no']}',
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Logout
              IconButton(
                icon: const Icon(Icons.logout_rounded,
                    color: Colors.white54),
                tooltip: 'Logout',
                onPressed: _logout,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Tab bar ──────────────────────────────────────────────────────────────

  Widget _buildTabBar() {
    return Container(
      color: const Color(0xFF0D2137),
      child: TabBar(
        controller: _tabCtrl,
        indicatorColor: const Color(0xFF00C853),
        indicatorWeight: 3,
        labelColor: const Color(0xFF00C853),
        unselectedLabelColor: Colors.white38,
        labelStyle: const TextStyle(
            fontWeight: FontWeight.w600, fontSize: 13),
        tabs: const [
          Tab(icon: Icon(Icons.person_outline, size: 20), text: 'Profile'),
          Tab(icon: Icon(Icons.bar_chart_rounded, size: 20), text: 'Academics'),
          Tab(icon: Icon(Icons.picture_as_pdf_rounded, size: 20), text: 'Marksheet'),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // TAB 1 — PROFILE
  // ═══════════════════════════════════════════════════════════════

  Widget _buildProfileTab() {
    final s = _student!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Avatar card
          _glassCard(
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00C853), Color(0xFF1DE9B6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00C853).withOpacity(0.4),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      (s['name'] as String? ?? '?')[0].toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  s['name'] as String? ?? '—',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${s['course']}  •  Semester ${s['semester']}',
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Info card
          _glassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Academic Details',
                    style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5)),
                const SizedBox(height: 14),
                _infoRow(Icons.badge_outlined, 'Roll Number',
                    '${s['roll_no']}'),
                _infoRow(Icons.school_outlined, 'Course',
                    s['course'] as String? ?? '—'),
                _infoRow(Icons.calendar_today_outlined, 'Semester',
                    'Semester ${s['semester']}'),
                const Divider(color: Colors.white12, height: 24),
                const Text('Personal Details',
                    style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5)),
                const SizedBox(height: 14),
                _infoRow(Icons.family_restroom_outlined, "Father's Name",
                    (s['father_name'] as String? ?? '').isEmpty
                        ? '—'
                        : s['father_name'] as String),
                _infoRow(Icons.family_restroom_outlined, "Mother's Name",
                    (s['mother_name'] as String? ?? '').isEmpty
                        ? '—'
                        : s['mother_name'] as String),
                _infoRow(Icons.phone_outlined, 'Mobile',
                    (s['mobile_number'] as String? ?? '').isEmpty
                        ? '—'
                        : s['mobile_number'] as String),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Action buttons
          _glassCard(
            child: Column(
              children: [
                _actionButton(
                  icon: Icons.edit_outlined,
                  label: 'Edit Profile',
                  color: const Color(0xFF3F51B5),
                  onTap: _openEditProfile,
                ),
                const SizedBox(height: 10),
                _actionButton(
                  icon: Icons.lock_reset_rounded,
                  label: 'Change Password',
                  color: const Color(0xFFFF6F00),
                  onTap: _openChangePassword,
                ),
                const SizedBox(height: 10),
                _actionButton(
                  icon: Icons.logout_rounded,
                  label: 'Logout',
                  color: Colors.redAccent,
                  onTap: _logout,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF00C853)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.white38, fontSize: 11)),
                Text(value,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 12),
              Text(label,
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.w600)),
              const Spacer(),
              Icon(Icons.chevron_right_rounded, color: color, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // TAB 2 — ACADEMICS
  // ═══════════════════════════════════════════════════════════════

  Widget _buildAcademicsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Semester selector
          _glassCard(
            child: Row(
              children: [
                const Icon(Icons.calendar_month_rounded,
                    color: Color(0xFF00C853), size: 20),
                const SizedBox(width: 12),
                const Text('Semester',
                    style: TextStyle(color: Colors.white70)),
                const Spacer(),
                if (_semesters.isEmpty)
                  const Text('No semesters',
                      style: TextStyle(color: Colors.white38))
                else
                  DropdownButton<int>(
                    value: _selectedSemester,
                    dropdownColor: const Color(0xFF1A2332),
                    underline: const SizedBox(),
                    style: const TextStyle(color: Colors.white),
                    items: _semesters
                        .map((s) => DropdownMenuItem<int>(
                              value: s['semester_number'] as int,
                              child: Text(
                                  'Semester ${s['semester_number']}'),
                            ))
                        .toList(),
                    onChanged: _onSemesterChanged,
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Performance circle
          if (_marksLoading)
            const Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(color: Color(0xFF00C853)),
            )
          else if (_marks.isEmpty)
            _emptyMarksCard()
          else ...[
            _glassCard(
              child: Column(
                children: [
                  const Text('Overall Performance',
                      style: TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 20),
                  CircularPercentIndicator(
                    radius: 80,
                    lineWidth: 10,
                    percent:
                        (_percentage / 100).clamp(0.0, 1.0),
                    animation: true,
                    animationDuration: 1000,
                    center: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${_percentage.toStringAsFixed(1)}%',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold),
                        ),
                        Text(
                          _grade,
                          style: TextStyle(
                              color: _percentage >= 50
                                  ? const Color(0xFF00C853)
                                  : Colors.redAccent,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    progressColor: _percentage >= 80
                        ? const Color(0xFF00C853)
                        : _percentage >= 50
                            ? const Color(0xFFFFB300)
                            : Colors.redAccent,
                    backgroundColor: Colors.white12,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _statPill(
                          'Total', '$_totalMarks / $_maxMarks',
                          const Color(0xFF3F51B5)),
                      const SizedBox(width: 12),
                      _statPill(
                          'Result',
                          _hasPassed ? 'PASS' : 'FAIL',
                          _hasPassed
                              ? const Color(0xFF00C853)
                              : Colors.redAccent),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Subject-wise marks
            _glassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Subject-wise Marks',
                      style: TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5)),
                  const SizedBox(height: 14),
                  ..._subjects.map((sub) {
                    final subName = sub['subject_name'] as String;
                    final markEntry = _marks.firstWhere(
                      (m) => m['subject'] == subName,
                      orElse: () => {'marks': 0},
                    );
                    final m = markEntry['marks'] as int;
                    final grade = _subjectGrade(m);
                    final color = _gradeColor(m);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(subName,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14)),
                                    const SizedBox(height: 2),
                                    Text('$m / 100',
                                        style: const TextStyle(
                                            color: Colors.white38,
                                            fontSize: 12)),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.15),
                                  borderRadius:
                                      BorderRadius.circular(8),
                                  border: Border.all(
                                      color: color.withOpacity(0.3)),
                                ),
                                child: Text(grade,
                                    style: TextStyle(
                                        color: color,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: m / 100,
                              minHeight: 6,
                              backgroundColor:
                                  Colors.white.withOpacity(0.08),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  color),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _emptyMarksCard() {
    return _glassCard(
      child: Column(
        children: [
          Icon(Icons.bar_chart_rounded,
              size: 52, color: Colors.white.withOpacity(0.2)),
          const SizedBox(height: 16),
          const Text('No marks recorded',
              style: TextStyle(color: Colors.white54, fontSize: 16)),
          const SizedBox(height: 6),
          const Text(
              'Marks for this semester haven\'t been entered yet.\nPlease check back later.',
              style: TextStyle(color: Colors.white24, fontSize: 13),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _statPill(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 15)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  color: Colors.white38, fontSize: 11)),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // TAB 3 — MARKSHEET
  // ═══════════════════════════════════════════════════════════════

  Widget _buildMarksheetTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Semester selector
          _glassCard(
            child: Row(
              children: [
                const Icon(Icons.calendar_month_rounded,
                    color: Color(0xFF00C853), size: 20),
                const SizedBox(width: 12),
                const Text('Select Semester',
                    style: TextStyle(color: Colors.white70)),
                const Spacer(),
                if (_semesters.isEmpty)
                  const Text('No semesters',
                      style: TextStyle(color: Colors.white38))
                else
                  DropdownButton<int>(
                    value: _selectedSemester,
                    dropdownColor: const Color(0xFF1A2332),
                    underline: const SizedBox(),
                    style: const TextStyle(color: Colors.white),
                    items: _semesters
                        .map((s) => DropdownMenuItem<int>(
                              value: s['semester_number'] as int,
                              child: Text(
                                  'Semester ${s['semester_number']}'),
                            ))
                        .toList(),
                    onChanged: _onSemesterChanged,
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Preview card
          _glassCard(
            child: Column(
              children: [
                // Marksheet preview header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00C853), Color(0xFF1DE9B6)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.picture_as_pdf_rounded,
                          color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Official Marksheet',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                            Text(
                              '${_student!['course']}  •  Semester ${_selectedSemester ?? '—'}',
                              style: TextStyle(
                                  color:
                                      Colors.white.withOpacity(0.8),
                                  fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Student quick info
                _infoRow(Icons.person_outline, 'Name',
                    _student!['name'] as String? ?? '—'),
                _infoRow(Icons.badge_outlined, 'Roll Number',
                    '${_student!['roll_no']}'),
                _infoRow(Icons.school_outlined, 'Course',
                    _student!['course'] as String? ?? '—'),

                const Divider(color: Colors.white12, height: 24),

                if (_marksLoading)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(
                        color: Color(0xFF00C853)),
                  )
                else if (_marks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(Icons.info_outline,
                            color: Colors.white.withOpacity(0.3),
                            size: 36),
                        const SizedBox(height: 8),
                        const Text(
                            'No marks available for this semester.',
                            style: TextStyle(
                                color: Colors.white38, fontSize: 13),
                            textAlign: TextAlign.center),
                      ],
                    ),
                  )
                else ...[
                  // Summary
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statPill('Total',
                          '$_totalMarks/$_maxMarks',
                          const Color(0xFF3F51B5)),
                      _statPill('Percentage',
                          '${_percentage.toStringAsFixed(1)}%',
                          const Color(0xFF00C853)),
                      _statPill('Grade', _grade,
                          _percentage >= 50
                              ? const Color(0xFF00C853)
                              : Colors.redAccent),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Download button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _generateMarksheet,
                      icon: const Icon(
                          Icons.picture_as_pdf_rounded,
                          size: 22),
                      label: const Text('View & Download PDF',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00C853),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ─── Glassmorphism card ───────────────────────────────────────────────────

  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: child,
        ),
      ),
    );
  }
}
