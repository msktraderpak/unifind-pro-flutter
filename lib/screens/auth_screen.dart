// File: lib/screens/auth_screen.dart
// Purpose: Animated Splash screen + Offline Login & Unlimited Registration.
// Sections: [AUTH] Splash Screen | [AUTH] Login Form | [AUTH] Register Form

import 'dart:async';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/database_helper.dart';
import '../models/app_models.dart';
import '../services/session_service.dart';
import '../widgets/custom_painters.dart';
import 'home_screen.dart';

// ===== [AUTH] SPLASH SCREEN =====
class SplashScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const SplashScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Wait briefly to show branding & real team photos, then route automatically
    Timer(const Duration(milliseconds: 1700), _goNext);
  }

  Future<void> _goNext() async {
    final savedUser = await SessionService.loadUser();
    if (!mounted) return;
    if (savedUser != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(
            currentUser: savedUser,
            onToggleTheme: widget.onToggleTheme,
            isDarkMode: widget.isDarkMode,
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AuthScreen(
            onToggleTheme: widget.onToggleTheme,
            isDarkMode: widget.isDarkMode,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.navy,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.navyLight,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.cyan, width: 2.5),
                ),
                child: const Icon(
                  Icons.travel_explore_rounded,
                  size: 56,
                  color: AppTheme.gold,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'UniFind Pro',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'GCUF Campus Lost & Found • 100% Offline',
                style: TextStyle(color: AppTheme.cyan, fontSize: 13.5),
              ),
              const SizedBox(height: 28),
              const TeamPhotoStrip(height: 120),
              const Spacer(),
              const CircularProgressIndicator(color: AppTheme.cyan, strokeWidth: 2.5),
              const SizedBox(height: 12),
              const Text(
                'BS-IT 5th (Morning B) • CIT-646',
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== [AUTH] LOGIN & REGISTER SCREEN =====
class AuthScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const AuthScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _busy = false;
  String _role = 'student';

  final _nameCtrl = TextEditingController();
  final _rollCtrl = TextEditingController();
  final _emailCtrl = TextEditingController(text: 'shehryar@gcuf.edu.pk');
  final _passCtrl = TextEditingController(text: '1234');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _rollCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  // ===== [AUTH] LOGIN LOGIC =====
  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (email.isEmpty || pass.isEmpty) {
      _showMsg('Please enter email and password.');
      return;
    }

    setState(() => _busy = true);

    if (_isLogin) {
      final user = await DatabaseHelper.instance.loginUser(email, pass);
      setState(() => _busy = false);
      if (user == null) {
        _showMsg('Invalid email or password.');
        return;
      }
      await SessionService.saveUser(user);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(
            currentUser: user,
            onToggleTheme: widget.onToggleTheme,
            isDarkMode: widget.isDarkMode,
          ),
        ),
      );
    } else {
      final name = _nameCtrl.text.trim();
      final roll = _rollCtrl.text.trim();
      if (name.isEmpty || roll.isEmpty) {
        setState(() => _busy = false);
        _showMsg('Please enter full name and roll number.');
        return;
      }
      final newUser = AppUser(
        fullName: name,
        rollNo: roll,
        email: email,
        password: pass,
        role: _role,
      );
      final err = await DatabaseHelper.instance.registerUser(newUser);
      setState(() => _busy = false);
      if (err != null) {
        _showMsg(err);
        return;
      }
      await SessionService.saveUser(newUser);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(
            currentUser: newUser,
            onToggleTheme: widget.onToggleTheme,
            isDarkMode: widget.isDarkMode,
          ),
        ),
      );
    }
  }

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // Quick-fill pre-seeded demo credentials during viva
  void _fillDemo(String email) {
    setState(() {
      _isLogin = true;
      _emailCtrl.text = email;
      _passCtrl.text = '1234';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('UniFind Pro — Sign In'),
        actions: [
          IconButton(
            tooltip: 'Toggle Theme',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TeamPhotoStrip(height: 112),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: true, label: Text('Login')),
                        ButtonSegment(value: false, label: Text('Register')),
                      ],
                      selected: {_isLogin},
                      onSelectionChanged: (s) => setState(() => _isLogin = s.first),
                    ),
                    const SizedBox(height: 14),
                    if (!_isLogin) ...[
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _rollCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Roll No (e.g. 242148)',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: _role,
                        decoration: const InputDecoration(
                          labelText: 'Account Role',
                          prefixIcon: Icon(Icons.admin_panel_settings_outlined),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'student', child: Text('Student')),
                          DropdownMenuItem(value: 'admin', child: Text('Admin')),
                        ],
                        onChanged: (v) => setState(() => _role = v ?? 'student'),
                      ),
                      const SizedBox(height: 10),
                    ],
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'University Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.navy,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      onPressed: _busy ? null : _submit,
                      icon: Icon(_isLogin ? Icons.login : Icons.person_add),
                      label: Text(_busy
                          ? 'Please wait...'
                          : (_isLogin ? 'Login to UniFind Pro' : 'Create Local Account')),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Quick Demo Accounts (Password: 1234)',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ActionChip(
                  label: const Text('Maryam (Student)'),
                  onPressed: () => _fillDemo('maryam@gcuf.edu.pk'),
                ),
                ActionChip(
                  label: const Text('Shehryar (Admin)'),
                  onPressed: () => _fillDemo('shehryar@gcuf.edu.pk'),
                ),
                ActionChip(
                  label: const Text('Bilal (Student)'),
                  onPressed: () => _fillDemo('bilal@gcuf.edu.pk'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}