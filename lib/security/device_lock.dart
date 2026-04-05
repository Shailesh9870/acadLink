import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';

class DeviceLock {
  static Future<String> getDeviceId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    if (Platform.isMacOS) {
      var macInfo = await deviceInfo.macOsInfo;
      return macInfo.systemGUID ?? "unknown_mac";
    } else if (Platform.isWindows) {
      var winInfo = await deviceInfo.windowsInfo;
      return winInfo.deviceId;
    }

    return "unknown_device";
  }
}
