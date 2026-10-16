import 'dart:async';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 5), () async {
      if (!mounted) return;

      final prefs = await AuthService.readUserFromPrefs();
      final savedNik = (prefs['nik'] ?? '').trim();

      if (!mounted) return;
      if (savedNik.isNotEmpty) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => DashboardScreen(
              username: savedNik,
              nama: prefs['nama'] ?? '',
              jabatan: prefs['jabatan'] ?? '',
              nik: savedNik,
              isAdmin: prefs['Is_Admin'] ?? '',
            ),
          ),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1976FF), Color(0xFF0647B8)],
          ),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.flutter_dash, size: 88, color: Colors.white),
            SizedBox(height: 18),
            Text('SURADE MOBILE',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('KOMPAK JUJUR JAYA', style: TextStyle(color: Colors.white70)),
            SizedBox(height: 44),
            SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5)),
            SizedBox(height: 12),
            Text('Memuat aplikasi...',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
