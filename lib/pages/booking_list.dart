// Lokasi: lib/pages/booking_list.dart
// (Final: Daftar Booking Aktif/Riwayat & FAB untuk New Booking)

import 'package:flutter/material.dart';
import 'package:project/helpers/database.dart';
import 'package:project/models/user_model.dart';
import 'package:project/pages/booking_detail.dart';
import 'package:project/pages/doctor_list.dart'; // Untuk FAB Add New Booking

// --- DEFINISI WARNA (dari main.dart) ---
const Color kTealDark = Color(0xFF00897B); // Hijau Gelap
const Color kOrange = Color(0xFFFF9800); // Oranye
const Color kBlueMedium = Color(0xFF2196F3); // Biru Sedang
const Color kTextDark = Color(0xFF333333); 
const Color kGreyLight = Color(0xFFEEEEEE); 

class BookingsListPage extends StatefulWidget {
  final User user;
  // TAMBAH: Parameter type. Default 'active' (Booking Aktif). 'history' (Riwayat).
  final String type; 

  const BookingsListPage({
    super.key, 
    required this.user,
    this.type = 'active', // Default: aktif
  });

  @override
  State<BookingsListPage> createState() => _BookingsListPageState();
}

class _BookingsListPageState extends State<BookingsListPage> {
  late Future<List<Map<String, dynamic>>> _bookingsFuture;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }
  
  void _loadBookings() {
    // Kita asumsikan ada fungsi di DatabaseHelper yang mendukung filter status
    // Untuk saat ini, kita gunakan yang lama, dan biarkan filtering terjadi di UI (Mock)
    _bookingsFuture = DatabaseHelper.instance.getGroupedBookingsForUser(widget.user.id!);
  }

  // Navigasi ke Halaman Doctor List untuk membuat booking baru
  void _goToNewBooking() {
    Navigator.push(
      context, 
      MaterialPageRoute(
        builder: (context) => DoctorsListPage(user: widget.user)
      )
    );
  }

  // Menentukan warna dan label status
  Color _getStatusColor(String status) {
    if (status == 'confirmed') return kTealDark;
    if (status == 'completed') return kBlueMedium;
    if (status == 'expired') return Colors.red;
    return Colors.grey;
  }
  
  String _getStatusLabel(String status) {
    if (status == 'confirmed') return 'Aktif';
    if (status == 'completed') return 'Selesai';
    if (status == 'expired') return 'Daluarsa';
    return 'Menunggu';
  }

  @override
  Widget build(BuildContext context) {
    // Tentukan judul halaman berdasarkan type
    final String pageTitle = widget.type == 'history' ? 'Riwayat Booking' : 'Janji Temu';

    return Scaffold(
      appBar: AppBar(
        title: Text(pageTitle),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _bookingsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: kTealDark));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
          }
          
          final allBookings = snapshot.data ?? [];

          // Logika Mock Filtering: 
          // 1. Jika type 'active', tampilkan yang statusnya 'confirmed'
          // 2. Jika type 'history', tampilkan yang statusnya 'completed' atau 'expired'
          final filteredBookings = allBookings.where((booking) {
            final status = booking['status'] ?? 'confirmed'; // Asumsi status default confirmed
            if (widget.type == 'history') {
              return status == 'completed' || status == 'expired';
            } else {
              // 'active'
              return status == 'confirmed';
            }
          }).toList();

          if (filteredBookings.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calendar_today, size: 80, color: Colors.grey.withAlpha(100)),
                    const SizedBox(height: 16),
                    Text(
                      widget.type == 'history' 
                        ? 'Tidak ada riwayat booking.' 
                        : 'Anda belum memiliki janji temu.', 
                      style: const TextStyle(color: Colors.grey, fontSize: 16)
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: filteredBookings.length,
            itemBuilder: (context, index) {
              final booking = filteredBookings[index];
              
              // --- Ambil data ---
              final String tanggal = booking['tanggalBooking'] ?? 'N/A';
              final String jamMulai = booking['sesiMulai'] ?? 'N/A';
              final String namaDokter = booking['namaDokter'] ?? 'Dr. Unknown';
              final String namaHewan = booking['namaHewan'] ?? 'Pet Unknown';
              final int durasi = booking['durasiTotal'] ?? 30;
              final String status = booking['status'] ?? 'confirmed'; // Ambil status dari DB

              // Kita pakai Card modern
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                margin: const EdgeInsets.only(bottom: 16.0), // Jarak antar card
                child: InkWell(
                  onTap: () {
                    // Pindah ke halaman Detail Booking
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookingDetailPage(bookingData: booking),
                      ),
                    // 'then' untuk auto-refresh saat kembali
                    ).then((_) => setState(() { _loadBookings(); }));
                  },
                  borderRadius: BorderRadius.circular(16.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- BARIS 1: Status & Tanggal ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Chip(
                              label: Text(_getStatusLabel(status), style: const TextStyle(color: Colors.white, fontSize: 12)),
                              backgroundColor: _getStatusColor(status),
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            ),
                            Text(
                              tanggal, 
                              style: const TextStyle(color: Colors.grey, fontSize: 13),
                            ),
                          ],
                        ),
                        const Divider(height: 20),

                        // --- BARIS 2: Detail Dokter & Hewan ---
                        Text(
                          'Dr. $namaDokter', 
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 18),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        
                        // Detail Waktu
                        Row(
                          children: [
                            const Icon(Icons.access_time, color: kOrange, size: 18),
                            const SizedBox(width: 8),
                            Text('$jamMulai ($durasi Menit)', style: const TextStyle(fontWeight: FontWeight.w600, color: kTextDark)),
                          ],
                        ),
                        const SizedBox(height: 4),

                        // Detail Pasien
                        Row(
                          children: [
                            const Icon(Icons.pets, color: kOrange, size: 18),
                            const SizedBox(width: 8),
                            Text('Pasien: $namaHewan', style: const TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      // FAB hanya muncul di halaman booking aktif (Indeks 1)
      floatingActionButton: widget.type == 'active' 
          ? FloatingActionButton.extended(
              onPressed: _goToNewBooking,
              backgroundColor: kTealDark,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Booking'),
            )
          : null,
    );
  }
}