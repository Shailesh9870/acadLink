import 'dart:io';

class DeviceStorage {
  static final String filePath = "device.lock";

  static Future<void> saveDeviceId(String id) async {
    final file = File(filePath);
    await file.writeAsString(id);
  }

  static Future<String?> getSavedDeviceId() async {
    final file = File(filePath);

    if (await file.exists()) {
      return await file.readAsString();
    }
    return null;
  }
}
