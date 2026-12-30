// File: lib/core/app_theme.dart
// Purpose: Central colors, light/dark themes, campus zones, and categories.
// Sections: [THEME] Colors & Palettes | [THEME] Campus Zones | [THEME] Categories

import 'package:flutter/material.dart';

// ===== [THEME] COLORS & PALETTES =====
class AppTheme {
  static const Color navy = Color(0xFF0A1937);
  static const Color navyLight = Color(0xFF142B59);
  static const Color cyan = Color(0xFF38BDF8);
  static const Color gold = Color(0xFFFBBF24);
  static const Color lostRed = Color(0xFFEF4444);
  static const Color foundGreen = Color(0xFF10B981);

  // Build crisp Light Theme for daytime campus use
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: navy,
      primary: navy,
      secondary: cyan,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: const Color(0xFFF4F7FB),
    appBarTheme: const AppBarTheme(
      backgroundColor: navy,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: navy, width: 1.6),
      ),
    ),
  );

  // Build sleek Dark Theme toggled from the Home screen
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: cyan,
      primary: cyan,
      secondary: gold,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: const Color(0xFF0B1120),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0F172A),
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF1E293B),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1E293B),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF334155)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF334155)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: cyan, width: 1.6),
      ),
    ),
  );

  // ===== [THEME] CAMPUS ZONES =====
  // Six tappable GCUF campus zones shown on the built-in zone map
  static const List<String> campusZones = [
    'IT Block',
    'Library',
    'Cafeteria',
    'Admin',
    'Parking',
    'Main Ground',
  ];

  // ===== [THEME] CATEGORIES =====
  // Categories used for filtering and Smart Auto-Match scoring
  static const List<String> categories = [
    'All',
    'Electronics',
    'ID Card',
    'Bag',
    'Keys',
    'Wallet',
    'Books',
  ];

  // Return an icon matching each item category
  static IconData categoryIcon(String category) {
    switch (category) {
      case 'Electronics':
        return Icons.devices_other_rounded;
      case 'ID Card':
        return Icons.badge_rounded;
      case 'Bag':
        return Icons.backpack_rounded;
      case 'Keys':
        return Icons.vpn_key_rounded;
      case 'Wallet':
        return Icons.account_balance_wallet_rounded;
      case 'Books':
        return Icons.menu_book_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}