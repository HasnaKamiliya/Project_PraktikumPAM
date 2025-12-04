// Lokasi: lib/pages/profile.dart

import 'dart:io'; 
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; 
import 'package:shared_preferences/shared_preferences.dart'; 
import 'package:project/helpers/database.dart';
import 'package:project/models/pet_model.dart';
import 'package:project/models/user_model.dart';
import 'package:project/pages/login.dart';
import 'package:project/pages/add_pet.dart';
import 'package:project/pages/time_converter.dart';
import 'package:project/pages/visit.dart';
import 'package:project/pages/booking_list.dart';
import 'package:project/pages/currency_converter.dart';

// --- DEFINISI WARNA (Konsisten dengan Home) ---
const Color kTealDark = Color(0xFF00897B);
const Color kBlueMedium = Color(0xFF2196F3);
const Color kOrange = Color(0xFFFF9800);
const Color kTextDark = Color(0xFF333333);
const Color kBackground = Color(0xFFF5F7FA);
const Color kLightBlueGradient = Color(0xFF81D4FA);

// --- HALAMAN PANDUAN BOOKING (Dipercantik) ---
class PanduanBookingPage extends StatelessWidget {
  const PanduanBookingPage({super.key});
  
  Widget _buildPanduanStep(int step, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: kTealDark.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$step',
              style: const TextStyle(color: kTealDark, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kTextDark)),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(color: Colors.grey.shade600, height: 1.4)),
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Panduan Booking', style: TextStyle(color: kTextDark, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: kTextDark),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_outline, color: kOrange),
                  SizedBox(width: 12),
                  Expanded(child: Text("Pastikan anda sudah menambah hewan sebelum membuat booking.", style: TextStyle(color: kOrange))),
                ],
              ),
            ),
            const SizedBox(height: 30),
            _buildPanduanStep(1, 'Pilih Dokter', 'Cari dokter hewan di menu "Vet" pada halaman Home. Anda bisa melihat spesialisasi dan pengalamannya.'),
            _buildPanduanStep(2, 'Isi Formulir', 'Tekan tombol "Book", lalu pilih Hewan Peliharaan Anda, Tanggal, dan Jam kunjungan.'),
            _buildPanduanStep(3, 'Konfirmasi', 'Cek kembali detail pesanan Anda. Jika sudah benar, tekan tombol konfirmasi.'),
            _buildPanduanStep(4, 'Selesai', 'Booking Anda berhasil! Cek statusnya di menu "Jadwal".'),
          ],
        ),
      ),
    );
  }
}


// --- MAIN PROFILE PAGE ---
class ProfilePage extends StatefulWidget {
  final User user;
  const ProfilePage({super.key, required this.user});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? _profileImage; 
  final ImagePicker _picker = ImagePicker();
  static const String _imageKey = 'profileImagePath'; 

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  void _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPath = prefs.getString(_imageKey);
    if (savedPath != null) {
      final file = File(savedPath);
      if (await file.exists() && mounted) {
        setState(() { _profileImage = file; });
      }
    }
  }

  void _showImageSourceActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.camera_alt, color: kTealDark),
              title: const Text('Ambil dari Kamera'),
              onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: kBlueMedium),
              title: const Text('Pilih dari Galeri'),
              onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source, imageQuality: 80);
    if (pickedFile != null) {
      final newFile = File(pickedFile.path);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_imageKey, newFile.path); 
      if (mounted) {
        setState(() { _profileImage = newFile; });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Foto profil berhasil diperbarui!')));
      }
    } 
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Yakin ingin keluar akun?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          TextButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (Route<dynamic> route) => false,
              );
            }, 
            child: const Text("Keluar", style: TextStyle(color: Colors.red))
          ),
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- 1. HEADER GRADIENT MELENGKUNG ---
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Background Gradient
                Container(
                  height: 180,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [kLightBlueGradient, kBlueMedium], // Biru ke Biru Muda
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                ),
                
                // Judul Halaman di Atas
                Positioned(
                  top: 50,
                  child: const Text(
                    "Profil Saya",
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),

                // Foto Profil (Menumpuk di tengah bawah header)
                Positioned(
                  bottom: -50,
                  child: GestureDetector(
                    onTap: () => _showImageSourceActionSheet(context),
                    child: Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.grey.shade200,
                            backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                            child: _profileImage == null
                                ? Text(widget.user.namaLengkap[0].toUpperCase(), style: const TextStyle(fontSize: 40, color: kBlueMedium, fontWeight: FontWeight.bold))
                                : null,
                          ),
                        ),
                        // Tombol Edit Kecil
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: kOrange,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2)
                            ),
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 60), // Space untuk foto profil yang menonjol

            // --- 2. NAMA USER ---
            Text(
              widget.user.namaLengkap,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kTextDark),
            ),

            const SizedBox(height: 30),

            // --- 3. MENU LIST ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildSectionTitle("Aktivitas"),
                  _buildProfileMenuItem(
                    context, 
                    icon: Icons.history, 
                    title: "Riwayat Booking", 
                    color: Colors.blue,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => BookingsListPage(user: widget.user, type: 'history')))
                  ),
                  _buildProfileMenuItem(
                    context, 
                    icon: Icons.book_online, 
                    title: "Panduan Aplikasi", 
                    color: Colors.purple,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const PanduanBookingPage()))
                  ),
                  _buildProfileMenuItem(
                    context, 
                    icon: Icons.store, 
                    title: "Kunjungi Klinik", 
                    color: Colors.green,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const VisitClinicPage()))
                  ),
                  
                  const SizedBox(height: 20),
                  // Tombol Logout
                  InkWell(
                    onTap: _logout,
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Center(
                        child: Text(
                          "Keluar Akun",
                          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10, left: 4),
        child: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
      ),
    );
  }

  Widget _buildProfileMenuItem(BuildContext context, {
    required IconData icon, 
    required String title, 
    required Color color,
    required VoidCallback onTap
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: kTextDark)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }
}