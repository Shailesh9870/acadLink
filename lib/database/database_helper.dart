import 'dart:io';
import 'package:college_management_system/utils/hash_helper.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  static Database? _database;

  // 🔹 DATABASE INIT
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
      version: 6, // 🔥 version upgrade
      onCreate: (db, version) async {
        // 👨‍🎓 STUDENTS
        await db.execute('''
        CREATE TABLE students(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          roll_no INTEGER UNIQUE,
          name TEXT,
          course TEXT,
          semester INTEGER,
          password TEXT
        )
        ''');

        // 🔥 DEV ONLY: reset on every run (remove in prod)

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

        // 📚 SUBJECTS
        await db.execute('''
        CREATE TABLE subjects(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          course TEXT,
          subject_name TEXT
        )
        ''');

        // 📝 MARKS
        await db.execute('''
        CREATE TABLE marks(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          student_id INTEGER,
          subject TEXT,
          marks INTEGER
        )
        ''');

        // 🔥 DEFAULT ADMIN
        await db.insert('admin', {'username': 'admin', 'password': '1234'});

        // 🔥 DEFAULT COURSES
        await db.insert('courses', {'course_name': 'BCA'});
        await db.insert('courses', {'course_name': 'BBA'});
        await db.insert('courses', {'course_name': 'BTECH'});

        // 🔥 DEFAULT STUDENT
        await db.insert('students', {
          'roll_no': 101,
          'name': 'Rahul Kumar',
          'course': 'BCA',
          'semester': 2,
          'password': HashHelper.hashPassword("1234"),
        });

        // 🔥 SUBJECTS (NORMALIZED)
        await db.insert('subjects', {
          'course': 'BCA',
          'subject_name': 'Programming',
        });
        await db.insert('subjects', {'course': 'BCA', 'subject_name': 'DBMS'});
        await db.insert('subjects', {'course': 'BCA', 'subject_name': 'Maths'});

        await db.insert('subjects', {'course': 'BTECH', 'subject_name': 'DSA'});
        await db.insert('subjects', {'course': 'BTECH', 'subject_name': 'OS'});
        await db.insert('subjects', {
          'course': 'BTECH',
          'subject_name': 'DBMS',
        });

        await db.insert('subjects', {
          'course': 'BBA',
          'subject_name': 'Management',
        });
        await db.insert('subjects', {
          'course': 'BBA',
          'subject_name': 'Finance',
        });

        // 🔥 SAMPLE MARKS
        await db.insert('marks', {
          'student_id': 1,
          'subject': 'Programming',
          'marks': 78,
        });
        await db.insert('marks', {
          'student_id': 1,
          'subject': 'DBMS',
          'marks': 82,
        });
      },

      // 🔥 SAFE MIGRATION
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 6) {
          await db.execute('''
          CREATE TABLE IF NOT EXISTS courses(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            course_name TEXT UNIQUE
          )
          ''');
        }
      },
    );

    return _database!;
  }

  // 🔹 ADD STUDENT
  static Future<void> addStudent({
    required int rollNo,
    required String name,
    required String course,
    required int semester,
    required String password,
  }) async {
    final db = await getDatabase();

    await db.insert('students', {
      'roll_no': rollNo,
      'name': name,
      'course': course.toUpperCase(), // 🔥 normalize
      'semester': semester,
      'password': password,
    }, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  // 🔹 GET STUDENT
  static Future<Map<String, dynamic>?> getStudent(int rollNo) async {
    final db = await getDatabase();

    final result = await db.query(
      'students',
      where: 'roll_no = ?',
      whereArgs: [rollNo],
    );

    return result.isNotEmpty ? result.first : null;
  }

  // 🔹 GET ALL STUDENTS
  static Future<List<Map<String, dynamic>>> getAllStudents() async {
    final db = await getDatabase();
    return await db.query('students');
  }

  // 🔹 COURSES
  static Future<void> addCourse(String name) async {
    try {
      final db = await getDatabase();

      await db.insert('courses', {
        'course_name': name.trim().toUpperCase(),
      }, conflictAlgorithm: ConflictAlgorithm.ignore);

      print("✅ Course inserted");
    } catch (e) {
      print("❌ ERROR ADDING COURSE: $e");
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> getCourses() async {
    final db = await getDatabase();
    return await db.query('courses');
  }

  // 🔹 SUBJECTS
  static Future<List<Map<String, dynamic>>> getSubjects(String course) async {
    final db = await getDatabase();

    return await db.query(
      'subjects',
      where: 'UPPER(course) = ?',
      whereArgs: [course.trim().toUpperCase()],
    );
  }

  // 🔹 MARKS
  static Future<List<Map<String, dynamic>>> getMarks(int studentId) async {
    final db = await getDatabase();

    return await db.query(
      'marks',
      where: 'student_id = ?',
      whereArgs: [studentId],
    );
  }

  // 🔹 SAVE / UPDATE MARKS
  static Future<void> saveMark(int studentId, String subject, int marks) async {
    final db = await getDatabase();

    final existing = await db.query(
      'marks',
      where: 'student_id = ? AND subject = ?',
      whereArgs: [studentId, subject],
    );

    if (existing.isNotEmpty) {
      await db.update(
        'marks',
        {'marks': marks},
        where: 'student_id = ? AND subject = ?',
        whereArgs: [studentId, subject],
      );
    } else {
      await db.insert('marks', {
        'student_id': studentId,
        'subject': subject,
        'marks': marks,
      });
    }
  }

  // 🔹 ANALYTICS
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

  static Future<Map<String, int>> getResultStats() async {
    final db = await getDatabase();

    final result = await db.rawQuery('''
      SELECT 
        SUM(CASE WHEN marks >= 50 THEN 1 ELSE 0 END) as pass,
        SUM(CASE WHEN marks < 50 THEN 1 ELSE 0 END) as fail
      FROM marks
    ''');

    return {
      "pass": result.first["pass"] as int? ?? 0,
      "fail": result.first["fail"] as int? ?? 0,
    };
  }
}
