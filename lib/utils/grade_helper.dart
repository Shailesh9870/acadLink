import 'package:flutter/material.dart';

/// Central grading logic for AcadLink.
/// New grading system:
///   90–100 → O
///   80–89  → A+
///   70–79  → A
///   60–69  → B
///   50–59  → C
///   40–49  → D
///   < 40   → F
///
/// Pass threshold: overall percentage >= 40 AND no individual subject < 40.
class GradeHelper {
  /// Returns letter grade for a given marks (out of 100) or percentage
  static String getGrade(num marks) {
    if (marks >= 90) return 'O';
    if (marks >= 80) return 'A+';
    if (marks >= 70) return 'A';
    if (marks >= 60) return 'B';
    if (marks >= 50) return 'C';
    if (marks >= 40) return 'D';
    return 'F';
  }

  /// Returns the color associated with a grade letter
  static Color gradeColor(String grade) {
    switch (grade) {
      case 'O':
        return const Color(0xFF00E5FF);
      case 'A+':
        return const Color(0xFF00E676);
      case 'A':
        return const Color(0xFF00C853);
      case 'B':
        return const Color(0xFF69F0AE);
      case 'C':
        return const Color(0xFFFFD740);
      case 'D':
        return const Color(0xFFFFAB40);
      default: // F
        return const Color(0xFFFF5252);
    }
  }

  /// Returns a color based on numeric marks (for progress bars etc.)
  static Color marksColor(num marks) {
    if (marks >= 80) return const Color(0xFF00C853);
    if (marks >= 60) return const Color(0xFFFFB300);
    if (marks >= 40) return const Color(0xFFFF6F00);
    return Colors.redAccent;
  }

  /// Whether a student has passed given overall percentage and all subject marks
  static bool hasPassed(double percentage, List<int> subjectMarks) {
    if (percentage < 40) return false;
    return subjectMarks.every((m) => m >= 40);
  }

  /// Whether a student has passed given just the percentage (no subject detail)
  static bool hasPassedByPercentage(double percentage) => percentage >= 40;
}
