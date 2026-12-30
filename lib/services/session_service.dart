// File: lib/services/session_service.dart
// Purpose: Persist login session and dark/light theme preference via SharedPreferences.
// Sections: [AUTH] Session Storage | [THEME] Dark Mode Storage

import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_models.dart';

class SessionService {
  static const _kLoggedIn = 'uf_logged_in';
  static const _kName = 'uf_name';
  static const _kRoll = 'uf_roll';
  static const _kEmail = 'uf_email';
  static const _kRole = 'uf_role';
  static const _kDarkMode = 'uf_dark_mode';

  // ===== [AUTH] SESSION STORAGE =====
  // Save active user details locally so they stay logged in across restarts
  static Future<void> saveUser(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLoggedIn, true);
    await prefs.setString(_kName, user.fullName);
    await prefs.setString(_kRoll, user.rollNo);
    await prefs.setString(_kEmail, user.email);
    await prefs.setString(_kRole, user.role);
  }

  // Read saved user from SharedPreferences on app launch
  static Future<AppUser?> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final isLogged = prefs.getBool(_kLoggedIn) ?? false;
    if (!isLogged) return null;
    return AppUser(
      fullName: prefs.getString(_kName) ?? 'Student',
      rollNo: prefs.getString(_kRoll) ?? '000000',
      email: prefs.getString(_kEmail) ?? '',
      password: '',
      role: prefs.getString(_kRole) ?? 'student',
    );
  }

  // Clear saved user session on logout
  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLoggedIn, false);
  }

  // ===== [THEME] DARK MODE STORAGE =====
  static Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kDarkMode) ?? false;
  }

  static Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkMode, isDark);
  }
}