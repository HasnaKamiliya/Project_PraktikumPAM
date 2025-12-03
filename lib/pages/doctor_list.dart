// Lokasi: lib/pages/doctor_list.dart

import 'package:flutter/material.dart';
import 'package:project/helpers/database.dart';
import 'package:project/models/doctor_model.dart';
import 'package:project/models/user_model.dart'; // <-- 1. IMPORT USER
import 'package:project/pages/doctor_detail.dart'; // <-- Import-mu sudah benar

// 2. UBAH JADI STATELESS TAPI TERIMA USER
class DoctorsListPage extends StatelessWidget {
  final User user; // <-- 3. TAMBAH VARIABEL USER
  const DoctorsListPage({super.key, required this.user}); // <-- 4. TAMBAH DI CONSTRUCTOR

  @override
  Widget build(BuildContext context) {
    // 5. Pindahkan Future-nya ke sini
    final Future<List<Doctor>> _doctorsFuture =
        DatabaseHelper.instance.getAllDoctors();

    return Scaffold(
      body: FutureBuilder<List<Doctor>>(
        future: _doctorsFuture,
        builder: (context, snapshot) {
          // --- (Bagian loading, error, data kosong) ---
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Belum ada dokter yang terdaftar.'),
            );
          }
          // --- (Akhir bagian itu) ---

          if (snapshot.hasData) {
            final doctors = snapshot.data!;
            
            // --- INI BAGIAN YANG SUDAH DILENGKAPI ---
            return ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: doctors.length, // <-- Tambah itemCount
              itemBuilder: (context, index) {
                final doctor = doctors[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  child: ListTile(
                    leading: Image.asset(
                      doctor.foto,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.person,
                          size: 40,
                          color: Colors.grey,
                        );
                      },
                    ),
                    title: Text(
                      doctor.namaDokter,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(doctor.spesialisasi),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          // Ini sudah benar (Oper 'user' dan 'doctor')
                          builder: (context) => DoctorDetailPage(
                            user: user,
                            doctor: doctor,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
            // --- AKHIR BAGIAN YANG DILENGKAPI ---
          }
          
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}