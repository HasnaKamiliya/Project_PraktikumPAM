// Lokasi: lib/pages/profile.dart
// (Tampilan Profil Lengkap dengan Menu dan Info User)

import 'package:flutter/material.dart';
import 'package:project/helpers/database.dart';
import 'package:project/models/pet_model.dart';
import 'package:project/models/user_model.dart';
import 'package:project/pages/login.dart';
import 'package:project/pages/add_pet.dart';
import 'package:project/pages/time_converter.dart'; // Tetap di-import jika TimeConverterPage digunakan di Settings
import 'package:project/pages/visit.dart';
// Import halaman yang dibutuhkan (walaupun belum ada filenya, ini untuk simulasi navigasi)
import 'package:project/pages/booking_list.dart'; // Untuk Riwayat Booking
import 'package:project/pages/currency_converter.dart'; // Untuk Setting Mata Uang

// --- DEFINISI WARNA (diambil dari main.dart agar kodingan ini standalone) ---
const Color kTealDark = Color(0xFF00897B);
const Color kBlueMedium = Color(0xFF2196F3);
const Color kOrange = Color(0xFFFF9800);
const Color kTextDark = Color(0xFF333333);
const Color kGreyLight = Color(0xFFEEEEEE);

class ProfilePage extends StatefulWidget {
  final User user;
  const ProfilePage({super.key, required this.user});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

// --- WIDGET DUMMY (PLACEHOLDER) ---
// Kita asumsikan ini adalah halaman Settings yang nanti dibuat di currency_converter.dart
class SettingsPage extends StatelessWidget {
  final User user; // Diperlukan untuk Setting Mata Uang/Waktu
  const SettingsPage({super.key, required this.user});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
}

// --- PROFILE STATE ---

class _ProfilePageState extends State<ProfilePage> {
  late Future<List<Pet>> _petsFuture;

  @override
  void initState() {
    super.initState();
    _loadPets();
  }

  void _loadPets() {
    // Pastikan ID tidak null sebelum dipanggil ke DB
    if (widget.user.id != null) {
      _petsFuture = DatabaseHelper.instance.getPetsForUser(widget.user.id!);
      setState(() {});
    }
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (Route<dynamic> route) => false,
    );
  }

  // void _goToAddPetPage() async {
  //   await Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       // FIX: AddPetPage harus menerima objek User, bukan hanya ID
  //       builder: (context) => AddPetPage(user: widget.user),
  //     ),
  //   );
  //   _loadPets();
  // }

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
      appBar: AppBar(
        title: const Text('Profil Pengguna'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: _logout,
          ),
        ],
      ),
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: _goToAddPetPage,
      //   label: const Text('Tambah Hewan'),
      //   icon: const Icon(Icons.add),
      //   backgroundColor: kBlueMedium,
      //   foregroundColor: Colors.white,
      // ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. BAGIAN INFO USER (Foto, Nama, NIM) ---
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: kTealDark.withAlpha(50),
                    child: Text(
                      widget.user.namaLengkap.substring(0, 1),
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: kTealDark,
                      ),
                    ),
                    // Ganti dengan NetworkImage jika ada URL foto
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.user.namaLengkap,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: kTextDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Text(
                  //   // FIX: Akses 'nim' sekarang sudah benar setelah User Model diperbarui
                  //   'NIM: ${widget.user.nim}',
                  //   style: const TextStyle(fontSize: 14, color: Colors.grey),
                  // ),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            // --- 2. MENU PANDUAN & RIWAYAT ---
            Text(
              'Aktivitas Saya',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: Colors.grey),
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
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: Colors.grey),
            ),
            const Divider(color: kGreyLight),

            // Setting (Mata Uang & Zona Waktu)
            _buildMenuItem(
              context: context,
              icon: Icons.settings,
              title: 'Pengaturan (Mata Uang & Waktu)',
              // FIX: Mengirim objek User ke SettingsPage (kita asumsikan SettingsPage membutuhkan User)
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
                  style: TextStyle(color: Colors.red),
                ),
                onTap: _logout,
              ),
            ),

            const SizedBox(height: 30),

            // Pet list removed from Profile per request
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
