import 'package:flutter/material.dart';
import 'screens/login_page.dart';
import 'security/device_lock.dart';
import 'security/device_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String currentId = await DeviceLock.getDeviceId();
  String? savedId = await DeviceStorage.getSavedDeviceId();

  // First time run
  if (savedId == null) {
    await DeviceStorage.saveDeviceId(currentId);
  }
  // Different device → BLOCK
  else if (savedId != currentId) {
    runApp(BlockedApp());
    return;
  }

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'College Management System',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LoginPage(),
    );
  }
}

class BlockedApp extends StatelessWidget {
  const BlockedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Device Blocked',
      home: Scaffold(
        body: Center(
          child: Text(
            'This device is not authorized to run this application.',
            style: TextStyle(fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
