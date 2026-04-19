import 'package:college_management_system/screens/admin/admin_home.dart';
import 'package:flutter/material.dart';
import 'screens/login_page.dart';
import 'security/device_lock.dart';
import 'security/device_storage.dart';

import 'dart:io';
import 'package:flutter/material.dart';
import 'screens/login_page.dart';
import 'security/device_lock.dart';
import 'security/device_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Apply device lock ONLY for desktop
  if (Platform.isWindows || Platform.isMacOS) {
    String currentId = await DeviceLock.getDeviceId();
    String? savedId = await DeviceStorage.getSavedDeviceId();

    if (savedId == null) {
      await DeviceStorage.saveDeviceId(currentId);
    } else if (savedId != currentId) {
      runApp(BlockedApp());
      return;
    }
  }

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AcadLink',

      theme: ThemeData(
        primaryColor: Color.fromARGB(255, 111, 213, 167),

        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFF8BC34A),
          primary: Color(0xFF8BC34A),
          secondary: Color(0xFFCDDC39),
        ),
        inputDecorationTheme: InputDecorationTheme(
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF8BC34A)),
          ),
        ),

        scaffoldBackgroundColor: Color.fromARGB(255, 206, 236, 219),

        appBarTheme: AppBarTheme(
          backgroundColor: Color.fromARGB(255, 90, 230, 169),
          foregroundColor: Colors.white,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color.fromARGB(255, 183, 222, 125),
            foregroundColor: Colors.black,
          ),
        ),

        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      home: LoginPage(),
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
