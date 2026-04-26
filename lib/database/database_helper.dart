import 'dart:io';
import 'package:college_management_system/utils/hash_helper.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  static Database? _database;

  // ══════════════════════════════════════════
  // 🔹 DATABASE INIT (v9)
  // ══════════════════════════════════════════
  static Future<Database> getDatabase() async {
    if (_database != null) return _database!;

    String path;

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      path = join(Directory.current.path, 'acadlink.db');
    } else {
      path = join(await getDatabasesPath(), 'acadlink.db');
    }

    _database = await openDatabase(
      path,
      version: 9,
      onCreate: (db, version) async {
        // 👨‍🎓 STUDENTS — roll_no is TEXT for alphanumeric support
        await db.execute('''
        CREATE TABLE students(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          roll_no TEXT UNIQUE,
          name TEXT,
          course TEXT,
          semester INTEGER,
          password TEXT,
          father_name TEXT DEFAULT '',
          mother_name TEXT DEFAULT '',
          mobile_number TEXT DEFAULT ''
        )
        ''');

        // 👩‍🏫 ADMIN
        await db.execute('''
        CREATE TABLE admin(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          username TEXT,
          password TEXT
        )
        ''');

        // 📚 COURSES
        await db.execute('''
        CREATE TABLE courses(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          course_name TEXT UNIQUE
        )
        ''');

        // 📅 SEMESTERS
        await db.execute('''
        CREATE TABLE semesters(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          course_name TEXT,
          semester_number INTEGER,
          UNIQUE(course_name, semester_number)
        )
        ''');

        // 📚 SUBJECTS
        await db.execute('''
        CREATE TABLE subjects(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          course TEXT,
          semester_number INTEGER,
          subject_name TEXT
        )
        ''');

        // 📝 MARKS — now includes semester_number for multi-semester history
        await db.execute('''
        CREATE TABLE marks(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          student_id INTEGER,
          semester_number INTEGER,
          subject TEXT,
          marks INTEGER,
          UNIQUE(student_id, semester_number, subject)
        )
        ''');

        // 🔥 DEFAULT ADMIN
        await db.insert('admin', {'username': 'admin', 'password': '1234'});

        // 🔥 DEFAULT COURSES
        await db.insert('courses', {'course_name': 'BCA'});
        await db.insert('courses', {'course_name': 'BBA'});
        await db.insert('courses', {'course_name': 'BTECH'});

        // 🔥 DEFAULT SEMESTERS
        for (var course in ['BCA', 'BTECH']) {
          for (var sem in [1, 2]) {
            await db.insert('semesters', {'course_name': course, 'semester_number': sem});
          }
        }
        await db.insert('semesters', {'course_name': 'BBA', 'semester_number': 1});

        // 🔥 DEFAULT STUDENT
        await db.insert('students', {
          'roll_no': '101',
          'name': 'Rahul Kumar',
          'course': 'BCA',
          'semester': 2,
          'password': HashHelper.hashPassword('1234'),
          'father_name': 'Ramesh Kumar',
          'mother_name': 'Sunita Kumar',
          'mobile_number': '9876543210',
        });

        // 🔥 DEFAULT SUBJECTS
        await db.insert('subjects', {'course': 'BCA', 'semester_number': 1, 'subject_name': 'Programming'});
        await db.insert('subjects', {'course': 'BCA', 'semester_number': 1, 'subject_name': 'Maths'});
        await db.insert('subjects', {'course': 'BCA', 'semester_number': 2, 'subject_name': 'DBMS'});
        await db.insert('subjects', {'course': 'BCA', 'semester_number': 2, 'subject_name': 'Data Structures'});
        await db.insert('subjects', {'course': 'BTECH', 'semester_number': 1, 'subject_name': 'DSA'});
        await db.insert('subjects', {'course': 'BTECH', 'semester_number': 1, 'subject_name': 'OS'});
        await db.insert('subjects', {'course': 'BTECH', 'semester_number': 2, 'subject_name': 'DBMS'});
        await db.insert('subjects', {'course': 'BTECH', 'semester_number': 2, 'subject_name': 'CN'});
        await db.insert('subjects', {'course': 'BBA', 'semester_number': 1, 'subject_name': 'Management'});
        await db.insert('subjects', {'course': 'BBA', 'semester_number': 1, 'subject_name': 'Finance'});

        // 🔥 SAMPLE MARKS for Rahul (BCA Sem 2)
        await db.insert('marks', {'student_id': 1, 'semester_number': 2, 'subject': 'DBMS', 'marks': 82});
        await db.insert('marks', {'student_id': 1, 'semester_number': 2, 'subject': 'Data Structures', 'marks': 78});
      },

      // 🔥 SAFE MIGRATION
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 7) {
          await db.execute('''
          CREATE TABLE IF NOT EXISTS semesters(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            course_name TEXT,
            semester_number INTEGER,
            UNIQUE(course_name, semester_number)
          )
          ''');

          final columns = await db.rawQuery('PRAGMA table_info(subjects)');
          final hasSemester = columns.any((col) => col['name'] == 'semester_number');
          if (!hasSemester) {
            await db.execute('ALTER TABLE subjects ADD COLUMN semester_number INTEGER DEFAULT 1');
          }

          final existingSubjects = await db.query('subjects');
          final courses = <String>{};
          for (var sub in existingSubjects) {
            courses.add(sub['course'] as String);
          }
          for (var course in courses) {
            await db.insert('semesters', {
              'course_name': course,
              'semester_number': 1,
            }, conflictAlgorithm: ConflictAlgorithm.ignore);
          }
        }

        if (oldVersion < 8) {
          final studentCols = await db.rawQuery('PRAGMA table_info(students)');
          final colNames = studentCols.map((c) => c['name'] as String).toSet();
          if (!colNames.contains('father_name')) {
            await db.execute("ALTER TABLE students ADD COLUMN father_name TEXT DEFAULT ''");
          }
          if (!colNames.contains('mother_name')) {
            await db.execute("ALTER TABLE students ADD COLUMN mother_name TEXT DEFAULT ''");
          }
          if (!colNames.contains('mobile_number')) {
            await db.execute("ALTER TABLE students ADD COLUMN mobile_number TEXT DEFAULT ''");
          }
        }

        if (oldVersion < 9) {
          // Add semester_number to marks table
          final marksCols = await db.rawQuery('PRAGMA table_info(marks)');
          final marksColNames = marksCols.map((c) => c['name'] as String).toSet();
          if (!marksColNames.contains('semester_number')) {
            await db.execute('ALTER TABLE marks ADD COLUMN semester_number INTEGER DEFAULT 1');
          }

          // Migrate students.roll_no from INTEGER to TEXT
          // SQLite requires table rebuild for column type changes
          await db.execute('''
            CREATE TABLE IF NOT EXISTS students_v9(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              roll_no TEXT UNIQUE,
              name TEXT,
              course TEXT,
              semester INTEGER,
              password TEXT,
              father_name TEXT DEFAULT '',
              mother_name TEXT DEFAULT '',
              mobile_number TEXT DEFAULT ''
            )
          ''');
          await db.execute('''
            INSERT OR IGNORE INTO students_v9(id, roll_no, name, course, semester, password, father_name, mother_name, mobile_number)
            SELECT id, CAST(roll_no AS TEXT), name, course, semester, password,
                   COALESCE(father_name, ''), COALESCE(mother_name, ''), COALESCE(mobile_number, '')
            FROM students
          ''');
          await db.execute('DROP TABLE students');
          await db.execute('ALTER TABLE students_v9 RENAME TO students');
        }
      },
    );

    return _database!;
  }

  // ══════════════════════════════════════════
  // 🔹 STUDENT METHODS
  // ══════════════════════════════════════════

  static Future<void> addStudent({
    required String rollNo,
    required String name,
    required String course,
    required int semester,
    required String password,
    String fatherName = '',
    String motherName = '',
    String mobileNumber = '',
  }) async {
    final db = await getDatabase();
    await db.insert('students', {
      'roll_no': rollNo.trim().toUpperCase(),
      'name': name,
      'course': course.toUpperCase(),
      'semester': semester,
      'password': password,
      'father_name': fatherName,
      'mother_name': motherName,
      'mobile_number': mobileNumber,
    }, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  static Future<void> updateStudent({
    required String rollNo,
    required String name,
    required String fatherName,
    required String motherName,
    required String mobileNumber,
  }) async {
    final db = await getDatabase();
    await db.update(
      'students',
      {
        'name': name,
        'father_name': fatherName,
        'mother_name': motherName,
        'mobile_number': mobileNumber,
      },
      where: 'roll_no = ?',
      whereArgs: [rollNo.trim().toUpperCase()],
    );
  }

  static Future<void> changeStudentPassword({
    required String rollNo,
    required String newHashedPassword,
  }) async {
    final db = await getDatabase();
    await db.update(
      'students',
      {'password': newHashedPassword},
      where: 'roll_no = ?',
      whereArgs: [rollNo.trim().toUpperCase()],
    );
  }

  /// Promote student to next semester
  static Future<void> promoteStudent(String rollNo) async {
    final db = await getDatabase();
    final student = await getStudent(rollNo);
    if (student == null) return;
    final currentSem = student['semester'] as int;
    await db.update(
      'students',
      {'semester': currentSem + 1},
      where: 'roll_no = ?',
      whereArgs: [rollNo.trim().toUpperCase()],
    );
  }

  static Future<void> deleteStudent(String rollNo) async {
    final db = await getDatabase();
    final student = await getStudent(rollNo);
    if (student != null) {
      await db.delete('marks', where: 'student_id = ?', whereArgs: [student['id']]);
    }
    await db.delete('students', where: 'roll_no = ?', whereArgs: [rollNo.trim().toUpperCase()]);
  }

  static Future<Map<String, dynamic>?> getStudent(String rollNo) async {
    final db = await getDatabase();
    final result = await db.query(
      'students',
      where: 'roll_no = ?',
      whereArgs: [rollNo.trim().toUpperCase()],
    );
    return result.isNotEmpty ? result.first : null;
  }

  static Future<List<Map<String, dynamic>>> getAllStudents() async {
    final db = await getDatabase();
    return await db.query('students');
  }

  /// Get students filtered by course and semester
  static Future<List<Map<String, dynamic>>> getStudentsByCourseAndSemester(
    String course,
    int semester,
  ) async {
    final db = await getDatabase();
    return await db.query(
      'students',
      where: 'UPPER(course) = ? AND semester = ?',
      whereArgs: [course.trim().toUpperCase(), semester],
    );
  }

  // ══════════════════════════════════════════
  // 🔹 COURSE METHODS
  // ══════════════════════════════════════════

  static Future<void> addCourse(String name) async {
    final db = await getDatabase();
    await db.insert('courses', {
      'course_name': name.trim().toUpperCase(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  /// Add a full course with semesters and subjects
  static Future<void> addCourseWithSemesters(
    String courseName,
    Map<int, List<String>> semesters,
  ) async {
    final db = await getDatabase();
    final normalizedCourse = courseName.trim().toUpperCase();

    await db.transaction((txn) async {
      await txn.insert('courses', {
        'course_name': normalizedCourse,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);

      for (var entry in semesters.entries) {
        int semNumber = entry.key;
        List<String> subjects = entry.value;

        await txn.insert('semesters', {
          'course_name': normalizedCourse,
          'semester_number': semNumber,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);

        for (var subject in subjects) {
          await txn.insert('subjects', {
            'course': normalizedCourse,
            'semester_number': semNumber,
            'subject_name': subject.trim(),
          });
        }
      }
    });
  }

  /// Delete a course — only if no students are linked
  static Future<bool> deleteCourse(String courseName) async {
    final db = await getDatabase();
    final linked = await db.query(
      'students',
      where: 'UPPER(course) = ?',
      whereArgs: [courseName.trim().toUpperCase()],
    );
    if (linked.isNotEmpty) return false;

    await db.transaction((txn) async {
      await txn.delete('subjects',
          where: 'UPPER(course) = ?', whereArgs: [courseName.trim().toUpperCase()]);
      await txn.delete('semesters',
          where: 'UPPER(course_name) = ?', whereArgs: [courseName.trim().toUpperCase()]);
      await txn.delete('courses',
          where: 'UPPER(course_name) = ?', whereArgs: [courseName.trim().toUpperCase()]);
    });
    return true;
  }

  static Future<List<Map<String, dynamic>>> getCourses() async {
    final db = await getDatabase();
    return await db.query('courses');
  }

  // ══════════════════════════════════════════
  // 🔹 SEMESTER METHODS
  // ══════════════════════════════════════════

  static Future<List<Map<String, dynamic>>> getSemesters(String courseName) async {
    final db = await getDatabase();
    return await db.query(
      'semesters',
      where: 'UPPER(course_name) = ?',
      whereArgs: [courseName.trim().toUpperCase()],
      orderBy: 'semester_number ASC',
    );
  }

  // ══════════════════════════════════════════
  // 🔹 SUBJECT METHODS
  // ══════════════════════════════════════════

  static Future<List<Map<String, dynamic>>> getSubjects(String course) async {
    final db = await getDatabase();
    return await db.query(
      'subjects',
      where: 'UPPER(course) = ?',
      whereArgs: [course.trim().toUpperCase()],
    );
  }

  static Future<List<Map<String, dynamic>>> getSubjectsBySemester(
    String course,
    int semester,
  ) async {
    final db = await getDatabase();
    return await db.query(
      'subjects',
      where: 'UPPER(course) = ? AND semester_number = ?',
      whereArgs: [course.trim().toUpperCase(), semester],
    );
  }

  /// Add a subject to a course+semester
  static Future<void> addSubject(String course, int semester, String subjectName) async {
    final db = await getDatabase();
    await db.insert('subjects', {
      'course': course.trim().toUpperCase(),
      'semester_number': semester,
      'subject_name': subjectName.trim(),
    });
  }

  /// Delete a subject — does NOT block on marks, admin must manage carefully
  static Future<void> deleteSubject(String course, int semester, String subjectName) async {
    final db = await getDatabase();
    await db.delete(
      'subjects',
      where: 'UPPER(course) = ? AND semester_number = ? AND subject_name = ?',
      whereArgs: [course.trim().toUpperCase(), semester, subjectName],
    );
  }

  // ══════════════════════════════════════════
  // 🔹 MARKS METHODS
  // ══════════════════════════════════════════

  static Future<List<Map<String, dynamic>>> getMarks(int studentId) async {
    final db = await getDatabase();
    return await db.query('marks', where: 'student_id = ?', whereArgs: [studentId]);
  }

  /// Get marks for a specific student + semester
  static Future<List<Map<String, dynamic>>> getMarksBySemester(
    int studentId,
    int semesterNumber,
  ) async {
    final db = await getDatabase();
    return await db.query(
      'marks',
      where: 'student_id = ? AND semester_number = ?',
      whereArgs: [studentId, semesterNumber],
    );
  }

  /// Get marks as Map (subject → marks) for a specific semester
  static Future<Map<String, int>> getMarksMapBySemester(
    int studentId,
    int semesterNumber,
  ) async {
    final marks = await getMarksBySemester(studentId, semesterNumber);
    return {
      for (var m in marks) m['subject'] as String: m['marks'] as int,
    };
  }

  /// Legacy: Get marks as Map (subject → marks) for easy pre-filling (uses all marks)
  static Future<Map<String, int>> getMarksMap(int studentId) async {
    final marks = await getMarks(studentId);
    return {
      for (var m in marks) m['subject'] as String: m['marks'] as int,
    };
  }

  /// Get marks filtered to a specific course+semester combination
  static Future<List<Map<String, dynamic>>> getMarksForSemester(
    int studentId,
    String course,
    int semester,
  ) async {
    return await getMarksBySemester(studentId, semester);
  }

  /// Save marks for a specific semester (upsert)
  static Future<void> saveMark(
    int studentId,
    String subject,
    int marks, {
    int semesterNumber = 1,
  }) async {
    final db = await getDatabase();

    final existing = await db.query(
      'marks',
      where: 'student_id = ? AND semester_number = ? AND subject = ?',
      whereArgs: [studentId, semesterNumber, subject],
    );

    if (existing.isNotEmpty) {
      await db.update(
        'marks',
        {'marks': marks},
        where: 'student_id = ? AND semester_number = ? AND subject = ?',
        whereArgs: [studentId, semesterNumber, subject],
      );
    } else {
      await db.insert('marks', {
        'student_id': studentId,
        'semester_number': semesterNumber,
        'subject': subject,
        'marks': marks,
      });
    }
  }

  // ══════════════════════════════════════════
  // 🔹 ANALYTICS
  // ══════════════════════════════════════════

  static Future<int> getStudentCount() async {
    final db = await getDatabase();
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM students');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  static Future<int> getCourseCount() async {
    final db = await getDatabase();
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM courses');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  static Future<int> getSubjectCount() async {
    final db = await getDatabase();
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM subjects');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// FIXED: pass+fail = total students (one count per student, not per mark row)
  /// A student PASSES if their average marks >= 40 across all their recorded marks.
  static Future<Map<String, int>> getResultStats() async {
    final db = await getDatabase();

    final result = await db.rawQuery('''
      SELECT 
        SUM(CASE WHEN avg_marks >= 40 THEN 1 ELSE 0 END) as pass,
        SUM(CASE WHEN avg_marks < 40 THEN 1 ELSE 0 END) as fail
      FROM (
        SELECT s.id, AVG(m.marks) as avg_marks
        FROM students s
        INNER JOIN marks m ON s.id = m.student_id
        GROUP BY s.id
      ) student_avgs
    ''');

    return {
      "pass": (result.first["pass"] as int?) ?? 0,
      "fail": (result.first["fail"] as int?) ?? 0,
    };
  }

  /// Returns {courseName: studentCount}
  static Future<Map<String, int>> getStudentsByCourse() async {
    final db = await getDatabase();
    final result = await db.rawQuery(
      'SELECT course, COUNT(*) as count FROM students GROUP BY course',
    );
    return {
      for (var r in result) r['course'] as String: r['count'] as int,
    };
  }

  /// Returns top N students by average marks
  static Future<List<Map<String, dynamic>>> getTopStudents({int limit = 5}) async {
    final db = await getDatabase();
    return await db.rawQuery('''
      SELECT s.name, s.roll_no, s.course,
             AVG(m.marks) as avg_marks
      FROM students s
      JOIN marks m ON s.id = m.student_id
      GROUP BY s.id
      ORDER BY avg_marks DESC
      LIMIT ?
    ''', [limit]);
  }
}
