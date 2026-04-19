import 'dart:io';
import 'package:path/path.dart';

class DeviceStorage {
  // 🔹 Get file path (cross-platform safe)
  static Future<File> _getFile() async {
    final dir = Directory.systemTemp; // works on desktop + mobile
    final path = join(dir.path, 'device.lock');

    return File(path);
  }

  // 🔹 Save Device ID
  static Future<void> saveDeviceId(String id) async {
    final file = await _getFile();
    await file.writeAsString(id);
  }

  // 🔹 Read Device ID
  static Future<String?> getSavedDeviceId() async {
    final file = await _getFile();

    if (await file.exists()) {
      return await file.readAsString();
    }
    return null;
  }
}
