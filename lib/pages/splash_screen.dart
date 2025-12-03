// Lokasi: lib/pages/splash_screen.dart

import 'dart:async'; // Untuk Timer
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:project/pages/login.dart'; // Halaman tujuan kita

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    // Panggil fungsi _navigateToHome() saat halaman ini pertama kali dibuat
    _navigateToHome();
  }

  // Fungsi untuk pindah halaman setelah 3 detik
  void _navigateToHome() async {
    // Tunggu 3 detik
    await Future.delayed(const Duration(seconds: 3), () {});
    
    // Pindah ke LandingPage dan HAPUS SplashScreen dari tumpukan
    // (biar user nggak bisa 'back' ke splash screen)
    if (mounted) { // Pastikan widget masih ada
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Kita pakai desain background yang sama persis
    // dengan landing_page.dart biar transisinya mulus
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        // Background Gradient (sama kayak landing_page)
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white,
              Color(0xFF81D4FA),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.6],
          ),
        ),
        // Logo di Tengah
        child: Center(
          child: Image.asset(
            'assets/images/halovet_logo.png',
            height: 250,
            width: 250,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}