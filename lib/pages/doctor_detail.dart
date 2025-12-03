// Lokasi: lib/pages/doctor_detail_page.dart
// (Versi BARU yang mengoper jadwal)

import 'package:flutter/material.dart';
import 'package:project/helpers/database.dart';
import 'package:project/models/doctor_model.dart';
import 'package:project/models/schedule_model.dart';
import 'package:project/models/user_model.dart';
import 'package:project/pages/add_booking.dart';

class DoctorDetailPage extends StatefulWidget {
  final Doctor doctor;
  final User user;

  const DoctorDetailPage({super.key, required this.doctor, required this.user});

  @override
  State<DoctorDetailPage> createState() => _DoctorDetailPageState();
}

class _DoctorDetailPageState extends State<DoctorDetailPage> {
  late Future<List<Schedule>> _scheduleFuture;

  // Variabel untuk menyimpan hasil jadwal
  List<Schedule>? _loadedSchedules;

  @override
  void initState() {
    super.initState();
    // Ambil data jadwal dan SIMPAN ke variabel _loadedSchedules
    _scheduleFuture = DatabaseHelper.instance
        .getSchedulesForDoctor(widget.doctor.id!)
        .then((schedules) {
          setState(() {
            _loadedSchedules = schedules;
          });
          return schedules;
        });
  }

  // UBAH FUNGSI INI
  void _goToBookingPage() {
    // Tombol ini hanya bisa ditekan jika _loadedSchedules sudah terisi
    if (_loadedSchedules != null && _loadedSchedules!.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookingPage(
            user: widget.user,
            doctor: widget.doctor,
            // OPER DATA JADWALNYA!
            schedules: _loadedSchedules!,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Dokter')),
      body: ListView(
        children: [
          // --- 1. Bagian Header Info Dokter ---
          _buildDoctorHeader(widget.doctor),
          const SizedBox(height: 24),

          // --- 2. Bagian Jadwal Praktek ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Jadwal Praktek',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 8),

          // --- 3. FutureBuilder untuk menampilkan Jadwal ---
          FutureBuilder<List<Schedule>>(
            future: _scheduleFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Text('Dokter ini belum memiliki jadwal.'),
                );
              }

              // Kita pakai variabel _loadedSchedules yang sudah disimpan
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _loadedSchedules!.length,
                itemBuilder: (context, index) {
                  final schedule = _loadedSchedules![index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 4.0,
                    ),
                    child: ListTile(
                      leading: const Icon(
                        Icons.calendar_month,
                        color: Colors.blue,
                      ),
                      title: Text(schedule.hari),
                      subtitle: Text(
                        'Jam ${schedule.jamMulai} - ${schedule.jamSelesai}',
                      ),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 100),
        ],
      ),

      // --- 4. Tombol "Book Now" di bawah ---
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(fontSize: 16),
          ),
          // Tombol akan 'disabled' (abu-abu) jika jadwal belum loading
          onPressed: _loadedSchedules == null ? null : _goToBookingPage,
          child: const Text('Buat Janji Temu'),
        ),
      ),
    );
  }

  // ... (fungsi _buildDoctorHeader biarkan sama) ...
  Widget _buildDoctorHeader(Doctor doctor) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Colors.blue.withOpacity(0.05),
      child: Row(
        children: [
          Image.asset(
            doctor.foto,
            width: 80,
            height: 80,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 80,
                height: 80,
                color: Colors.grey[200],
                child: const Icon(Icons.person, size: 50, color: Colors.grey),
              );
            },
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doctor.namaDokter,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  doctor.spesialisasi,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
