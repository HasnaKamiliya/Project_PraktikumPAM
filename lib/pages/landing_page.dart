// // Lokasi: lib/pages/landing_page.dart
// // (Revisi Ketiga: Gradient Biru-Putih, Logo Lebih Besar)

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:project/pages/login.dart';
// import 'package:project/pages/regist.dart';

// class LandingPage extends StatelessWidget {
//   const LandingPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;

//     return Scaffold(
//       // Atur warna status bar biar sesuai background gradient
//       appBar: AppBar(
//         toolbarHeight: 0,
//         backgroundColor: Colors.transparent, // AppBar transparan
//         elevation: 0,
//         systemOverlayStyle: const SystemUiOverlayStyle(
//           statusBarColor: Colors.transparent, // Status bar transparan
//           statusBarIconBrightness: Brightness.dark, // Ikon & teks jadi gelap
//           statusBarBrightness: Brightness.light, // Untuk iOS
//         ),
//       ),
//       extendBodyBehindAppBar: true, // Biar body bisa sampai ke belakang status bar

//       body: Stack(
//         children: [
//           // --- 1. Latar Belakang (GRADIENT BIRU MUDA - PUTIH) ---
//           _buildBackground(),

//           // --- 2. Konten di Atas BG (Hanya Logo, Lebih Besar) ---
//           Align(
//             alignment: Alignment.topCenter,
//             child: _buildHeaderContent(),
//           ),

//           // --- 3. Kartu Putih di Bawah (Warna Tombol Sama) ---
//           Align(
//             alignment: Alignment.bottomCenter,
//             child: _buildBottomCard(context, size),
//           ),
//         ],
//       ),
//     );
//   }

//   // --- WIDGET HELPER UNTUK LATAR BELAKANG (GRADIENT BIRU MUDA - PUTIH) ---
//   Widget _buildBackground() {
//     return Container(
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             Colors.white, 
//             Color(0xFF81D4FA)    
//           ],
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//           stops: [0.0, 0.6], // <-- Mengatur seberapa jauh warna putih dimulai
//         ),
//       ),
//     );
//   }

//   // --- WIDGET HELPER UNTUK LOGO (LEBIH BESAR) ---
//   Widget _buildHeaderContent() {
//     return SafeArea(
//       child: Padding(
//         padding: const EdgeInsets.only(top: 80.0), // Padding disesuaikan
//         child: Column(
//           children: [
//             // Gambar Logo HaloVet (lebih besar)
//             Image.asset(
//               'assets/images/halovet_logo.png',
//               height: 250, // <-- Diperbesar
//               width: 250,  // <-- Diperbesar
//               fit: BoxFit.contain,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // --- WIDGET HELPER UNTUK KARTU BAWAH (Sama dengan sebelumnya) ---
//   Widget _buildBottomCard(BuildContext context, Size size) {
//     return Container(
//       height: size.height * 0.38,
//       width: double.infinity,
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(
//           top: Radius.circular(40.0),
//         ),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             const Text(
//               "Let's get started",
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 26,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.black,
//               ),
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               "Enjoy the features we've provided,\nand stay healthy!",
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 16,
//                 color: Colors.grey,
//               ),
//             ),
//             const SizedBox(height: 32),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(vertical: 16),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   side: BorderSide(color: Colors.grey.shade300),
//                 ),
//                 elevation: 1,
//               ),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const RegisterPage()),
//                 );
//               },
//               child: const Text(
//                 'Register',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.black,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFFFF9800),
//                 padding: const EdgeInsets.symmetric(vertical: 16),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 elevation: 1,
//               ),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const LoginPage()),
//                 );
//               },
//               child: const Text(
//                 'Log In',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }