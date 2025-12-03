// Lokasi: lib/pages/profile.dart

import 'dart:io'; // Untuk menggunakan tipe File
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Untuk memilih gambar
import 'package:shared_preferences/shared_preferences.dart'; // Untuk penyimpanan persisten
import 'package:project/helpers/database.dart';
import 'package:project/models/pet_model.dart';
import 'package:project/models/user_model.dart';
import 'package:project/pages/login.dart';
import 'package:project/pages/add_pet.dart';
import 'package:project/pages/time_converter.dart';
import 'package:project/pages/visit.dart';
import 'package:project/pages/booking_list.dart';
import 'package:project/pages/currency_converter.dart';

// --- DEFINISI WARNA ---
const Color kTealDark = Color(0xFF00897B);
const Color kBlueMedium = Color(0xFF2196F3);
const Color kOrange = Color(0xFFFF9800);
const Color kTextDark = Color(0xFF333333);
const Color kGreyLight = Color(0xFFEEEEEE);

// --- WIDGET DUMMY ---
class SettingsPage extends StatelessWidget {
  final User user;
  const SettingsPage({super.key, required this.user});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Pengaturan Aplikasi')),
      body: const Center(
        child: Text(
          'Fitur Pengaturan (Mata Uang & Waktu) ada di sini.',
          style: TextStyle(color: kTextDark),
        ),
      ),
    );
  }
}

// Halaman Panduan Booking
class PanduanBookingPage extends StatelessWidget {
  const PanduanBookingPage({super.key});
  
  Widget _buildPanduanStep(int step, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: kTealDark,
            child: Text(
              '$step',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: kTealDark,
                  ),
                ),
                Text(subtitle, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panduan Booking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cara Mudah Booking Appointment:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            _buildPanduanStep(
              1,
              'Pilih Dokter',
              'Cari dokter berdasarkan spesialisasi hewan Anda di halaman Beranda atau Dokter List.',
            ),
            _buildPanduanStep(
              2,
              'Lihat Jadwal',
              'Masuk ke Detail Dokter, cek jadwal ketersediaan, dan pastikan jam yang Anda pilih tidak bertabrakan.',
            ),
            _buildPanduanStep(
              3,
              'Pilih Hewan',
              'Saat menekan "Book Appointment", Anda akan diminta memilih hewan peliharaan yang sudah Anda daftarkan.',
            ),
            _buildPanduanStep(
              4,
              'Konfirmasi',
              'Tinjau ringkasan booking dan lakukan konfirmasi. Status booking aktif akan muncul di halaman Booking.',
            ),
            const SizedBox(height: 20),
            const Text('Selamat booking!'),
          ],
        ),
      ),
    );
  }
}


// --- MAIN WIDGET ---
class ProfilePage extends StatefulWidget {
  final User user;
  const ProfilePage({super.key, required this.user});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

// --- PROFILE STATE ---

class _ProfilePageState extends State<ProfilePage> {
  late Future<List<Pet>> _petsFuture;
  
  // State untuk foto profil dan ImagePicker
  File? _profileImage; 
  final ImagePicker _picker = ImagePicker();
  static const String _imageKey = 'profileImagePath'; // Kunci penyimpanan SharedPreferences

  @override
  void initState() {
    super.initState();
    _loadPets();
    _loadProfileImage(); // Muat foto profil saat halaman di-inisialisasi
  }

  void _loadPets() {
    if (widget.user.id != null) {
      _petsFuture = DatabaseHelper.instance.getPetsForUser(widget.user.id!);
      setState(() {});
    }
  }

  // Fungsi untuk memuat path foto dari penyimpanan lokal (SharedPreferences)
  void _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPath = prefs.getString(_imageKey);
    
    if (savedPath != null) {
      final file = File(savedPath);
      // Cek apakah file masih ada di path tersebut
      if (await file.exists() && mounted) {
        setState(() {
          _profileImage = file;
        });
      }
    }
  }

  // Fungsi untuk menampilkan pilihan sumber gambar (kamera/galeri)
  void _showImageSourceActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.camera_alt, color: kTealDark),
              title: const Text('Ambil dari Kamera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: kTealDark),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  // Fungsi untuk mengambil, menyimpan path, dan mengatur gambar
  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 80, 
      maxWidth: 800,
      maxHeight: 800,
    );

    if (pickedFile != null) {
      final newFile = File(pickedFile.path);
      
      // 1. Simpan File path ke SharedPreferences (agar persisten)
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_imageKey, newFile.path); 
      
      // 2. Perbarui state untuk menampilkan gambar
      if (mounted) {
        setState(() {
          _profileImage = newFile;
        });
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Foto profil berhasil diperbarui!'))
        );
      }
      
      // TODO: Tambahkan logika upload ke server/database di sini
    } 
  }


  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (Route<dynamic> route) => false,
    );
  }

  // --- WIDGET HELPER MENU ITEM ---
  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Widget destinationPage,
    Color color = kTextDark,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: kTealDark),
        title: Text(title, style: TextStyle(color: color)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destinationPage),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Latar belakang putih
      appBar: AppBar(
        title: const Text('Profil Pengguna'),
        backgroundColor: kTealDark,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. BAGIAN INFO USER (Foto, Nama, NIM) ---
            Center(
              child: Column(
                children: [
                  // GESTUREDETECTOR untuk Edit Foto Profil
                  GestureDetector(
                    onTap: () => _showImageSourceActionSheet(context),
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: kTealDark.withAlpha(50),
                          // Gunakan FileImage jika _profileImage tidak null
                          backgroundImage: _profileImage != null 
                              ? FileImage(_profileImage!) as ImageProvider<Object>
                              : null, 
                          child: _profileImage == null
                              ? Text(
                                  widget.user.namaLengkap.substring(0, 1),
                                  style: const TextStyle(
                                    fontSize: 40,
                                    fontWeight: FontWeight.bold,
                                    color: kTealDark,
                                  ),
                                )
                              : null,
                        ),
                        // Ikon edit di pojok kanan bawah
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            height: 30,
                            width: 30,
                            decoration: BoxDecoration(
                              color: kTealDark,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  Text(
                    widget.user.namaLengkap,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: kTextDark,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            // --- 2. MENU PANDUAN & RIWAYAT ---
            Text(
              'Aktivitas Saya',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey),
            ),
            const Divider(color: kGreyLight),

            // Panduan Booking
            _buildMenuItem(
              context: context,
              icon: Icons.lightbulb_outline,
              title: 'Panduan Booking',
              destinationPage: const PanduanBookingPage(),
            ),

            // Riwayat Booking (Booking yang sudah lewat/selesai)
            _buildMenuItem(
              context: context,
              icon: Icons.history,
              title: 'Riwayat Booking',
              destinationPage: BookingsListPage(
                user: widget.user,
                type: 'history',
              ),
            ),

            const SizedBox(height: 24),

            // --- 3. MENU PENGATURAN & LAINNYA ---
            Text(
              'Pengaturan & Informasi',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey),
            ),
            const Divider(color: kGreyLight),

            // Setting (Mata Uang & Zona Waktu)
            _buildMenuItem(
              context: context,
              icon: Icons.settings,
              title: 'Pengaturan (Mata Uang & Waktu)',
              destinationPage: SettingsPage(user: widget.user),
            ),

            // Kunjungi Toko Kami (Menggunakan VisitClinicPage yang sudah ada)
            _buildMenuItem(
              context: context,
              icon: Icons.store_mall_directory,
              title: 'Kunjungi Toko Kami',
              destinationPage: const VisitClinicPage(),
            ),

            // Tombol Logout Khusus
            Card(
              margin: const EdgeInsets.only(top: 8),
              elevation: 0.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Keluar (Logout)',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
                onTap: _logout,
              ),
            ),

            const SizedBox(height: 30 + 24),
          ],
        ),
      ),
    );
  }
}