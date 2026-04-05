import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _database;

  static Future<Database> getDatabase() async {
    if (_database != null) return _database!;

    // Initialize FFI
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final dbPath = await databaseFactory.getDatabasesPath();
    final path = join(dbPath, 'acadlink.db');

    _database = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
          CREATE TABLE students(
            roll_no INTEGER PRIMARY KEY,
            name TEXT,
            course TEXT,
            semester INTEGER
          )
          ''');

          // Insert sample data
          await db.insert('students', {
            'roll_no': 101,
            'name': 'Rahul Kumar',
            'course': 'BCA',
            'semester': 2,
          });

          await db.insert('students', {
            'roll_no': 102,
            'name': 'Aman Singh',
            'course': 'BCA',
            'semester': 2,
          });
        },
      ),
    );

    return _database!;
  }

  static Future<Map<String, dynamic>?> getStudent(int rollNo) async {
    final db = await getDatabase();

    final result = await db.query(
      'students',
      where: 'roll_no = ?',
      whereArgs: [rollNo],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }
}
