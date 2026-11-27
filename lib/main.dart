
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loginpagefordatingapp/View/splashScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';
import 'firebase_options.dart';
import 'controller/doodle_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  Get.put(DoodleController());

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static void setThemeColor(BuildContext context, Color newColor) {
    context
        .findAncestorStateOfType<_MyAppState>()
        ?.updateTheme(newColor);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Color seedColor = const Color.fromARGB(255, 161, 231, 253);

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  // Load saved theme color
  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();

    final colorValue = prefs.getInt('themeColor');

    if (!mounted) return;

    setState(() {
      if (colorValue != null) {
        seedColor = Color(colorValue);
      }
    });
  }

  // Update and save theme color
  Future<void> updateTheme(Color newColor) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('themeColor', newColor.value);

    if (!mounted) return;

    setState(() {
      seedColor = newColor;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Dating App',
      debugShowCheckedModeBanner: false,

      // Only Light Theme
      theme: lightTheme(seedColor),
      themeMode: ThemeMode.light,

      home: Splashscreen(
        seedColor: seedColor,
        onThemeChange: updateTheme,
      ),
    );
  }
}
