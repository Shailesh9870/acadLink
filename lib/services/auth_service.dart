import '../database/database_helper.dart';
import '../utils/hash_helper.dart';

class AuthService {
  // ─── Student Login (hashed password) ─────────────────────────────────────

  static Future<Map<String, dynamic>?> loginStudent(
    String rollNo,
    String password,
  ) async {
    final db = await DatabaseHelper.getDatabase();
    final hashed = HashHelper.hashPassword(password);

    final result = await db.query(
      'students',
      where: 'roll_no = ? AND password = ?',
      whereArgs: [rollNo.trim().toUpperCase(), hashed],
    );

    return result.isNotEmpty ? result.first : null;
  }

  // ─── Admin Login (plain text) ──────────────────────────────────────────────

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
