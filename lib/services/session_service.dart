import 'package:shared_preferences/shared_preferences.dart';

/// Handles persistent login session using SharedPreferences.
/// Session types: 'admin' | 'student'
class SessionService {
  static const String _keyType = 'session_type';
  static const String _keyRollNo = 'session_roll_no';

  // ─── Save Sessions ───────────────────────────────────────────────────────

  static Future<void> saveAdminSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyType, 'admin');
    await prefs.remove(_keyRollNo);
  }

  /// Now stores roll_no as String to support alphanumeric
  static Future<void> saveStudentSession(String rollNo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyType, 'student');
    await prefs.setString(_keyRollNo, rollNo.trim().toUpperCase());
  }

  // ─── Read Session ────────────────────────────────────────────────────────

  /// Returns 'admin', 'student', or null if no session.
  static Future<String?> getSessionType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyType);
  }

  /// Returns roll number (String) if student session exists, else null.
  static Future<String?> getSessionRollNo() async {
    final prefs = await SharedPreferences.getInstance();
    // Support both old int storage and new string storage
    final strVal = prefs.getString(_keyRollNo);
    if (strVal != null) return strVal;
    final intVal = prefs.getInt(_keyRollNo);
    if (intVal != null) return intVal.toString();
    return null;
  }

  // ─── Clear Session ───────────────────────────────────────────────────────

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyType);
    await prefs.remove(_keyRollNo);
  }
}
