// File: lib/main.dart
// Purpose: App entry point, loads saved Dark/Light mode and launches SplashScreen.
// Sections: [APP] Entry Point | [THEME] Root MaterialApp

import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'screens/auth_screen.dart';
import 'services/session_service.dart';

// ===== [APP] ENTRY POINT =====
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isDark = await SessionService.loadDarkMode();
  runApp(UniFindApp(initialDarkMode: isDark));
}

// ===== [THEME] ROOT MATERIAL APP =====
class UniFindApp extends StatefulWidget {
  final bool initialDarkMode;
  const UniFindApp({super.key, required this.initialDarkMode});

  @override
  State<UniFindApp> createState() => _UniFindAppState();
}

class _UniFindAppState extends State<UniFindApp> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
  }

  // Switch between Light and Dark theme and save choice offline
  void _toggleTheme() {
    setState(() => _isDarkMode = !_isDarkMode);
    SessionService.saveDarkMode(_isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniFind Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: SplashScreen(
        isDarkMode: _isDarkMode,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}