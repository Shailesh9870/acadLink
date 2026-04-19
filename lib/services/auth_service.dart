import '../database/database_helper.dart';

class AuthService {
  // 🔹 Student Login
  static Future<Map<String, dynamic>?> loginStudent(
    int rollNo,
    String password,
  ) async {
    final db = await DatabaseHelper.getDatabase();

    final result = await db.query(
      'students',
      where: 'roll_no = ? AND password = ?',
      whereArgs: [rollNo, password],
    );

    return result.isNotEmpty ? result.first : null;
  }

  // 🔹 Admin Login
  static Future<bool> loginAdmin(String username, String password) async {
    final db = await DatabaseHelper.getDatabase();

    final result = await db.query(
      'admin',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    return result.isNotEmpty;
  }
}
