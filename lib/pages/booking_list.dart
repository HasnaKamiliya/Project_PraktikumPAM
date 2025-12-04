// Lokasi: lib/pages/booking_list.dart

import 'package:flutter/material.dart';
import 'package:project/helpers/database.dart';
import 'package:project/models/user_model.dart';
import 'package:project/pages/booking_detail.dart';
import 'package:project/pages/doctor_list.dart';

// --- TEMA WARNA (Sesuai Screenshot HaloVet & Home) ---
const Color kTealDark = Color(0xFF00897B);      
const Color kOrange = Color(0xFFFF9800);        
const Color kBlueMedium = Color(0xFF2196F3);    
const Color kTextDark = Color(0xFF333333); 
const Color kBackground = Color(0xFFF5F7FA);

class BookingsListPage extends StatefulWidget {
  final User user;
  final String type; // 'active' atau 'history'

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
    setState(() {
      _bookingsFuture = DatabaseHelper.instance.getGroupedBookingsForUser(widget.user.id!);
    });
  }

  void _goToNewBooking() {
    Navigator.push(
      context, 
      MaterialPageRoute(
        builder: (context) => DoctorsListPage(user: widget.user)
      )
    ).then((_) => _loadBookings()); // Refresh saat kembali
  }

  // Helper untuk warna status
  Color _getStatusColor(String status) {
    if (status == 'confirmed') return kTealDark; 
    if (status == 'completed') return kBlueMedium;
    if (status == 'expired') return Colors.redAccent;
    return Colors.grey;
  }

  String _getStatusLabel(String status) {
    if (status == 'confirmed') return 'Confirmed';
    if (status == 'completed') return 'Selesai';
    if (status == 'expired') return 'Batal';
    return 'Menunggu';
  }

  @override
  Widget build(BuildContext context) {
    final String pageTitle = widget.type == 'history' ? 'Riwayat' : 'Jadwal Temu';
    final bool isHistory = widget.type == 'history';

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: Text(
          pageTitle, 
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
        ),
        backgroundColor: Color(0xFF81D4FA),
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: kTextDark),
        automaticallyImplyLeading: false, // Hilangkan tombol back default jika di dalam tab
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

          // Filter Booking
          final filteredBookings = allBookings.where((booking) {
            final status = booking['status'] ?? 'confirmed'; 
            if (isHistory) {
              return status == 'completed' || status == 'expired';
            } else {
              return status == 'confirmed';
            }
          }).toList();

          if (filteredBookings.isEmpty) {
            return _buildEmptyState(isHistory);
          }

          return ListView.builder(
            // Padding bawah ekstra besar (100) biar list paling bawah tidak ketutup FAB & Nav Bar
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120), 
            itemCount: filteredBookings.length,
            itemBuilder: (context, index) {
              final booking = filteredBookings[index];
              // Panggil fungsi kartu yang baru (mirip Home)
              return _buildHomeStyleBookingCard(booking);
            },
          );
        },
      ),
      
      // --- PERBAIKAN FAB (FLOATING ACTION BUTTON) ---
      // Tambahkan Padding bottom: 90 agar FAB naik ke atas Bottom Navigation Bar
      floatingActionButton: !isHistory 
          ? Padding(
              padding: const EdgeInsets.only(bottom: 90.0), 
              child: FloatingActionButton(
                onPressed: _goToNewBooking,
                backgroundColor: kOrange, // Warna oranye sesuai screenshot login
                child: const Icon(Icons.add, color: Colors.white, size: 28),
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildEmptyState(bool isHistory) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)]
            ),
            child: Icon(
              isHistory ? Icons.history_edu_rounded : Icons.calendar_today_rounded, 
              size: 50, 
              color: Colors.grey.shade400
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isHistory 
              ? 'Belum ada riwayat booking.' 
              : 'Belum ada jadwal.', 
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.w500)
          ),
        ],
      ),
    );
  }

  // --- WIDGET KARTU BARU (GAYA HOME) ---
  Widget _buildHomeStyleBookingCard(Map<String, dynamic> booking) {
    final String tanggal = booking['tanggalBooking'] ?? '-';
    final String jamMulai = booking['sesiMulai'] ?? '-';
    final String namaDokter = booking['namaDokter'] ?? 'Dokter';
    final String spesialisasi = booking['spesialisasi'] ?? 'Dokter Hewan';
    final String namaHewan = booking['namaHewan'] ?? '-';
    final String status = booking['status'] ?? 'confirmed';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookingDetailPage(bookingData: booking),
          ),
        ).then((_) => _loadBookings());
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          // Gradient Teal Khas HaloVet
          gradient: const LinearGradient(
            colors: [kTealDark, Color(0xFF00695C)], 
            begin: Alignment.topLeft,
            end: Alignment.bottomRight
          ), 
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: kTealDark.withOpacity(0.3), 
              blurRadius: 10, 
              offset: const Offset(0, 5)
            )
          ],
        ),
        child: Column(
          children: [
            // Bagian Atas: Avatar, Nama, Badge Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const CircleAvatar(
                        radius: 22, 
                        backgroundColor: Colors.white, 
                        child: Icon(Icons.person, color: kTealDark, size: 24)
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Drh. $namaDokter", 
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
                        ),
                        const SizedBox(height: 4),
                        Text(
                          spesialisasi, 
                          style: const TextStyle(color: Colors.white70, fontSize: 12)
                        ),
                      ],
                    )
                  ],
                ),
                // Badge Status
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2), 
                    borderRadius: BorderRadius.circular(10)
                  ),
                  child: Text(
                    _getStatusLabel(status), 
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)
                  ),
                )
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Bagian Bawah: Info Tanggal, Jam, Hewan (Kotak Gelap Transparan)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.15), 
                borderRadius: BorderRadius.circular(16)
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoChip(Icons.calendar_today_rounded, tanggal),
                  Container(width: 1, height: 20, color: Colors.white24), // Pemisah Vertical
                  _buildInfoChip(Icons.access_time_rounded, jamMulai),
                  Container(width: 1, height: 20, color: Colors.white24), // Pemisah Vertical
                  _buildInfoChip(Icons.pets_rounded, namaHewan),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  // Widget kecil untuk icon + text putih
  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 16),
        const SizedBox(width: 8),
        Text(
          text, 
          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)
        ),
      ],
    );
  }
}