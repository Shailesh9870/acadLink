import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../database/database_helper.dart';

class AddCoursePage extends StatefulWidget {
  @override
  _AddCoursePageState createState() => _AddCoursePageState();
}

class _AddCoursePageState extends State<AddCoursePage> {
  final courseController = TextEditingController();
  bool isLoading = false;
  bool isSaved = false;

  // Semester data: list of (semesterNumber, list of subject controllers)
  List<SemesterData> semesters = [];

  @override
  void dispose() {
    courseController.dispose();
    for (var sem in semesters) {
      for (var ctrl in sem.subjectControllers) {
        ctrl.dispose();
      }
    }
    super.dispose();
  }

  void addSemester() {
    setState(() {
      int nextNum = semesters.isEmpty
          ? 1
          : semesters.last.number + 1;
      semesters.add(SemesterData(
        number: nextNum,
        subjectControllers: [TextEditingController()],
      ));
      isSaved = false;
    });
  }

  void removeSemester(int index) {
    setState(() {
      for (var ctrl in semesters[index].subjectControllers) {
        ctrl.dispose();
      }
      semesters.removeAt(index);
      // Re-number semesters
      for (int i = 0; i < semesters.length; i++) {
        semesters[i].number = i + 1;
      }
      isSaved = false;
    });
  }

  void addSubject(int semIndex) {
    setState(() {
      semesters[semIndex].subjectControllers.add(TextEditingController());
      isSaved = false;
    });
  }

  void removeSubject(int semIndex, int subIndex) {
    setState(() {
      semesters[semIndex].subjectControllers[subIndex].dispose();
      semesters[semIndex].subjectControllers.removeAt(subIndex);
      isSaved = false;
    });
  }

  Future<void> saveCourse() async {
    // Validate course name
    String courseName = courseController.text.trim();
    if (courseName.isEmpty) {
      showMsg("Please enter a course name", isError: true);
      return;
    }

    // Validate at least 1 semester
    if (semesters.isEmpty) {
      showMsg("Please add at least one semester", isError: true);
      return;
    }

    // Validate all subjects
    for (var sem in semesters) {
      if (sem.subjectControllers.isEmpty) {
        showMsg("Semester ${sem.number} has no subjects", isError: true);
        return;
      }
      for (int i = 0; i < sem.subjectControllers.length; i++) {
        if (sem.subjectControllers[i].text.trim().isEmpty) {
          showMsg(
            "Subject ${i + 1} in Semester ${sem.number} is empty",
            isError: true,
          );
          return;
        }
      }
    }

    setState(() => isLoading = true);

    try {
      // Build semesters map
      Map<int, List<String>> semesterMap = {};
      for (var sem in semesters) {
        semesterMap[sem.number] = sem.subjectControllers
            .map((c) => c.text.trim())
            .toList();
      }

      await DatabaseHelper.addCourseWithSemesters(courseName, semesterMap);

      setState(() {
        isLoading = false;
        isSaved = true;
      });

      showMsg("Course '$courseName' saved with ${semesters.length} semester(s)! ✅");
    } catch (e) {
      showMsg("Error saving course: $e", isError: true);
      setState(() => isLoading = false);
    }
  }

  void resetForm() {
    courseController.clear();
    for (var sem in semesters) {
      for (var ctrl in sem.subjectControllers) {
        ctrl.dispose();
      }
    }
    setState(() {
      semesters = [];
      isSaved = false;
    });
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
                    child: const Icon(Icons.library_add,
                        color: Color(0xFF00C853), size: 28),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add Course',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Create a course with semesters and subjects',
                          style: TextStyle(fontSize: 13, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // 🔹 STEP 1: Course Name
              _buildSectionCard(
                icon: Icons.school,
                title: 'Step 1: Course Name',
                child: TextField(
                  controller: courseController,
                  textCapitalization: TextCapitalization.characters,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Course Name',
                    labelStyle: const TextStyle(color: Colors.white54),
                    hintText: 'e.g. BTECH, BCA, MBA',
                    hintStyle: const TextStyle(color: Colors.white24),
                    prefixIcon: const Icon(Icons.book_outlined, color: Colors.white38),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.06),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF00C853), width: 1.5),
                    ),
                  ),
                  onChanged: (_) {
                    if (isSaved) setState(() => isSaved = false);
                  },
                ),
              ),

              const SizedBox(height: 16),

              // 🔹 STEP 2: Semesters
              _buildSectionCard(
                icon: Icons.calendar_month,
                title: "Step 2: Add Semesters & Subjects",
                child: Column(
                  children: [
                    // Semester cards
                    ...semesters.asMap().entries.map((entry) {
                      int semIndex = entry.key;
                      SemesterData sem = entry.value;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: const Color(0xFF2E7D32).withValues(alpha: 0.3),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            // Semester header
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2E7D32)
                                    .withValues(alpha: 0.08),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(11),
                                  topRight: Radius.circular(11),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.view_timeline_outlined,
                                    size: 20,
                                    color: const Color(0xFF00C853),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Semester ${sem.number}",
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF00C853),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    "${sem.subjectControllers.length} subject(s)",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white54,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  InkWell(
                                    onTap: () => removeSemester(semIndex),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade50,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Icon(
                                        Icons.close,
                                        size: 18,
                                        color: Colors.red.shade400,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Subject fields
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                children: [
                                  ...sem.subjectControllers
                                      .asMap()
                                      .entries
                                      .map((subEntry) {
                                    int subIndex = subEntry.key;
                                    TextEditingController ctrl =
                                        subEntry.value;

                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 10),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 28,
                                            height: 28,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF00C853)
                                                  .withValues(alpha: 0.15),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              "${subIndex + 1}",
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF00C853),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: TextField(
                                              controller: ctrl,
                                              style: const TextStyle(color: Colors.white),
                                              decoration: InputDecoration(
                                                hintText:
                                                    "Subject ${subIndex + 1}",
                                                hintStyle: const TextStyle(color: Colors.white38),
                                                contentPadding:
                                                    const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 12,
                                                        vertical: 10),
                                                filled: true,
                                                fillColor: Colors.white.withValues(alpha: 0.06),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8),
                                                  borderSide: BorderSide.none,
                                                ),
                                                enabledBorder: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(8),
                                                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                                                ),
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8),
                                                  borderSide:
                                                      const BorderSide(
                                                    color:
                                                        Color(0xFF00C853),
                                                    width: 1.5,
                                                  ),
                                                ),
                                              ),
                                              onChanged: (_) {
                                                if (isSaved) {
                                                  setState(
                                                      () => isSaved = false);
                                                }
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          if (sem.subjectControllers.length >
                                              1)
                                            InkWell(
                                              onTap: () => removeSubject(
                                                  semIndex, subIndex),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.all(4),
                                                child: Icon(
                                                  Icons
                                                      .remove_circle_outline,
                                                  size: 20,
                                                  color:
                                                      Colors.red.shade400,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  }),

                                  // Add Subject button
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton.icon(
                                      onPressed: () =>
                                          addSubject(semIndex),
                                      icon: const Icon(Icons.add,
                                          size: 18,
                                          color: Color(0xFF2E7D32)),
                                      label: const Text(
                                        "Add Subject",
                                        style: TextStyle(
                                          color: Color(0xFF2E7D32),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    // Add Semester button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: addSemester,
                        icon: const Icon(Icons.add_circle_outline,
                            color: Color(0xFF2E7D32)),
                        label: Text(
                          semesters.isEmpty
                              ? "Add Semester 1"
                              : "Add Semester ${semesters.length + 1}",
                          style: const TextStyle(color: Color(0xFF2E7D32)),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(
                            color: const Color(0xFF2E7D32).withValues(alpha: 0.4),
                            style: BorderStyle.solid,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 🔹 Action Buttons
              Row(
                children: [
                  // Save Course
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : saveCourse,
                        icon: isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(isSaved ? Icons.check_circle : Icons.save),
                        label: Text(isSaved ? "Saved ✅" : "Save Course"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSaved
                              ? const Color(0xFF43A047)
                              : const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Reset
                  SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: resetForm,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reset'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white54,
                        side: const BorderSide(color: Colors.white24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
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
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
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
}

/// Data class to hold semester state
class SemesterData {
  int number;
  List<TextEditingController> subjectControllers;

  SemesterData({
    required this.number,
    required this.subjectControllers,
  });
}
