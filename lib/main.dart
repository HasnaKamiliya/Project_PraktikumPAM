// Lokasi: lib/main.dart

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart'; // (Ini mungkin ada)
import 'package:project/helpers/notification.dart'; // (Ini mungkin ada)
import 'package:project/pages/splash_screen.dart';

// import 'package:project/pages/landing_page.dart'; 

Future<void> main() async {
  // (Biarkan semua kode 'init' notifikasi & 'intl' di sini)
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null); 
  await NotificationHelper.instance.init(); 

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Booking Dokter Hewan',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      debugShowCheckedModeBanner: false,
      
      // --- GANTI INI ---
      // home: const LoginPage(), 
      
      // --- MENJADI INI ---
      home: const SplashScreen(), // Halaman pertamamu sekarang
    );
  }
}