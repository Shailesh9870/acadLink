import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../database/database_helper.dart';
import '../../utils/grade_helper.dart';
import 'marksheet_view.dart';

class GenerateMarksheetPage extends StatefulWidget {
  /// Optional: pre-fill the roll number (e.g. from Analytics → student action)
  final String? prefillRollNo;

  GenerateMarksheetPage({super.key, this.prefillRollNo});

  @override
  _GenerateMarksheetPageState createState() => _GenerateMarksheetPageState();
}

class _GenerateMarksheetPageState extends State<GenerateMarksheetPage>
    with SingleTickerProviderStateMixin {
  final rollController = TextEditingController();

  Map<String, dynamic>? student;
  List<Map<String, dynamic>> subjects = [];
  Map<String, TextEditingController> markControllers = {};

  bool isLoading = false;
  bool marksSaved = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOut,
    );
    // Pre-fill roll number if provided
    if (widget.prefillRollNo != null) {
      rollController.text = widget.prefillRollNo!;
      WidgetsBinding.instance.addPostFrameCallback((_) => loadStudent());
    }
  }

  @override
  void dispose() {
    rollController.dispose();
    for (var c in markControllers.values) {
      c.dispose();
    }
    _animController.dispose();
    super.dispose();
  }

  // 🔹 Load student + subjects + existing marks
  Future<void> loadStudent() async {
    final rollText = rollController.text.trim();

    if (rollText.isEmpty) {
      showMsg('Please enter a roll number', isError: true);
      return;
    }

    setState(() {
      isLoading = true;
      marksSaved = false;
    });

    try {
      final data = await DatabaseHelper.getStudent(rollText);

      if (data == null) {
        showMsg('No student found with Roll No. $rollText', isError: true);
        setState(() {
          student = null;
          subjects = [];
          isLoading = false;
        });
        _animController.reverse();
        return;
      }

      final subs = await DatabaseHelper.getSubjectsBySemester(
        data['course'],
        data['semester'] as int,
      );
      final existingMarks = await DatabaseHelper.getMarksMapBySemester(
        data['id'] as int,
        data['semester'] as int,
      );

      // Dispose old controllers
      for (var c in markControllers.values) {
        c.dispose();
      }

      final newControllers = <String, TextEditingController>{};
      for (var sub in subs) {
        final subName = sub['subject_name'] as String;
        final existing = existingMarks[subName];
        newControllers[subName] = TextEditingController(
          text: existing != null ? existing.toString() : '',
        );
      }

      setState(() {
        student = data;
        subjects = subs;
        markControllers = newControllers;
        isLoading = false;
      });

      _animController.forward();
    } catch (e) {
      showMsg('Error loading student: $e', isError: true);
      setState(() => isLoading = false);
    }
  }

  // 🔹 Save Marks (scoped to student's current semester)
  Future<void> saveMarks() async {
    if (student == null) return;

    // Validate all marks
    for (var sub in subjects) {
      String subjectName = sub['subject_name'];
      String text = markControllers[subjectName]!.text.trim();
      if (text.isEmpty) {
        showMsg('Please enter marks for $subjectName', isError: true);
        return;
      }
      int? marks = int.tryParse(text);
      if (marks == null || marks < 0 || marks > 100) {
        showMsg('Marks for $subjectName must be between 0 and 100', isError: true);
        return;
      }
    }

    setState(() => isLoading = true);
    final semesterNumber = student!['semester'] as int;

    try {
      for (var sub in subjects) {
        String subjectName = sub['subject_name'];
        int marks = int.parse(markControllers[subjectName]!.text.trim());
        await DatabaseHelper.saveMark(
          student!['id'] as int,
          subjectName,
          marks,
          semesterNumber: semesterNumber,
        );
      }

      setState(() {
        isLoading = false;
        marksSaved = true;
      });

      showMsg('Marks saved for Semester $semesterNumber ✅');
    } catch (e) {
      showMsg('Error saving marks: $e', isError: true);
      setState(() => isLoading = false);
    }
  }

  // 🔹 Generate Marksheet — navigate to preview
  void generateMarksheet() {
    if (student == null) return;

    List<Map<String, dynamic>> subjectMarks = [];
    int totalMarks = 0;

    for (var sub in subjects) {
      String subjectName = sub['subject_name'];
      String text = markControllers[subjectName]!.text.trim();
      if (text.isEmpty) {
        showMsg('Please enter and save marks before generating', isError: true);
        return;
      }
      int marks = int.tryParse(text) ?? 0;
      totalMarks += marks;

      subjectMarks.add({
        'subject': subjectName,
        'marks': marks,
        'grade': GradeHelper.getGrade(marks),
      });
    }

    int maxMarks = subjects.length * 100;
    int percentage = maxMarks > 0 ? (totalMarks * 100) ~/ maxMarks : 0;
    String overallGrade = GradeHelper.getGrade(percentage);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MarksheetView(
          name: student!['name'] as String,
          rollNo: student!['roll_no'] as String,
          course: student!['course'] as String,
          semester: student!['semester'] as int,
          subjectMarks: subjectMarks,
          totalMarks: totalMarks,
          maxMarks: maxMarks,
          percentage: percentage,
          overallGrade: overallGrade,
        ),
      ),
    );
  }



  void showMsg(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError
            ? Colors.red.shade600
            : const Color.fromARGB(255, 56, 142, 60),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 🔹 HEADER
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00C853).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.assignment,
                        color: Color(0xFF00C853), size: 28),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Generate Marksheet",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          "Enter roll number to load student details & enter marks",
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // 🔹 STEP 1: Roll No Input
              _buildSectionCard(
                icon: Icons.search,
                title: "Step 1: Enter Roll Number",
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: rollController,
                        keyboardType: TextInputType.text,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                        ],
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Roll Number',
                          labelStyle: const TextStyle(color: Colors.white54),
                          hintText: 'e.g. 101 or U2351037',
                          hintStyle: const TextStyle(color: Colors.white24),
                          prefixIcon: const Icon(Icons.badge_outlined, color: Colors.white38),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFF00C853), width: 2),
                          ),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.06),
                        ),
                        onSubmitted: (_) => loadStudent(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : loadStudent,
                        icon: isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.person_search),
                        label: const Text("Get Details"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 🔹 STUDENT DETAILS + MARKS (animated)
              if (student != null)
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      const SizedBox(height: 16),

                      // 🔹 STEP 2: Student Details
                      _buildSectionCard(
                        icon: Icons.person,
                        title: "Step 2: Student Details",
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF00C853).withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: const Color(0xFF00C853),
                                child: Text(
                                  student!['name']
                                      .toString()
                                      .substring(0, 1)
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      student!['name'],
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        _infoChip(Icons.badge,
                                            "Roll No: ${student!['roll_no']}"),
                                        _infoChip(Icons.school,
                                            student!['course']),
                                        _infoChip(Icons.calendar_month,
                                            "Semester ${student!['semester']}"),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // 🔹 STEP 3: Marks Entry
                      _buildSectionCard(
                        icon: Icons.edit_note,
                        title: "Step 3: Enter Marks (out of 100)",
                        child: Column(
                          children: [
                            // Table Header
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00C853)
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      "Subject",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF00C853),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 100,
                                    child: Text(
                                      "Marks",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF00C853),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 8),

                            // Subject rows
                            ...subjects.asMap().entries.map((entry) {
                              int index = entry.key;
                              var sub = entry.value;
                              String subjectName = sub['subject_name'];

                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: index.isEven
                                      ? Colors.white.withValues(alpha: 0.06)
                                      : Colors.white.withValues(alpha: 0.03),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.menu_book_outlined,
                                            size: 18,
                                            color: Colors.white54,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              subjectName,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: 100,
                                      child: TextField(
                                        controller:
                                            markControllers[subjectName],
                                        keyboardType:
                                            TextInputType.number,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                          LengthLimitingTextInputFormatter(
                                              3),
                                        ],
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: "0-100",
                                          hintStyle: const TextStyle(
                                              color: Colors.white38),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 10),
                                          filled: true,
                                          fillColor: Colors.white
                                              .withValues(alpha: 0.08),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            borderSide: BorderSide(
                                                color: Colors.white
                                                    .withValues(alpha: 0.15)),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            borderSide: BorderSide(
                                                color: Colors.white
                                                    .withValues(alpha: 0.15)),
                                          ),
                                          focusedBorder:
                                              OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            borderSide: const BorderSide(
                                              color: Color(0xFF00C853),
                                              width: 2,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 🔹 STEP 4: Action Buttons
                      Row(
                        children: [
                          // Save Marks
                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: ElevatedButton.icon(
                                onPressed: isLoading ? null : saveMarks,
                                icon: isLoading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Icon(marksSaved
                                        ? Icons.check_circle
                                        : Icons.save),
                                label: Text(marksSaved
                                    ? "Marks Saved ✅"
                                    : "Save Marks"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: marksSaved
                                      ? const Color(0xFF43A047)
                                      : const Color(0xFF1565C0),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  elevation: 2,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Generate Marksheet
                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: ElevatedButton.icon(
                                onPressed: generateMarksheet,
                                icon: const Icon(
                                    Icons.picture_as_pdf),
                                label: const Text(
                                    "Generate Marksheet"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xFF2E7D32),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  elevation: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    ));
  }

  // 🔹 Reusable Section Card
  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF00C853), size: 22),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  // 🔹 Info Chip Widget
  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF00C853).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: const Color(0xFF00C853).withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF00C853)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF00C853),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
