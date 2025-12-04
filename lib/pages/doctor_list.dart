// Lokasi: lib/pages/doctor_list.dart

import 'package:flutter/material.dart';
import 'package:project/helpers/database.dart';
import 'package:project/models/doctor_model.dart';
import 'package:project/models/user_model.dart';
import 'package:project/pages/doctor_detail.dart';

const Color kTealDark = Color(0xFF00897B);      
const Color kBlueMedium = Color(0xFF2196F3);    
const Color kOrange = Color(0xFFFF9800);       
const Color kTextDark = Color(0xFF333333);  
const Color kLightBlueGradient = Color(0xFF81D4FA);

class DoctorsListPage extends StatelessWidget {
  final User user;
  
  const DoctorsListPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    // Kita panggil data dokter di sini
    final Future<List<Doctor>> _doctorsFuture = DatabaseHelper.instance.getAllDoctors();

    return Scaffold(
      backgroundColor: Colors.grey[100], // Background agak abu biar Card-nya pop-up
      body: Column(
        children: [
          // --- 1. HEADER KREATIF ---
          _buildHeader(context),

          // --- 2. LIST DOKTER ---
          Expanded(
            child: FutureBuilder<List<Doctor>>(
              future: _doctorsFuture,
              builder: (context, snapshot) {
                // Handle Loading
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                // Handle Error
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                // Handle Kosong
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_off, size: 60, color: Colors.grey),
                        SizedBox(height: 10),
                        Text('Belum ada dokter tersedia.'),
                      ],
                    ),
                  );
                }

                final doctors = snapshot.data!;

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 10, left: 16, right: 16, bottom: 20),
                  itemCount: doctors.length,
                  itemBuilder: (context, index) {
                    final doctor = doctors[index];
                    return _buildDoctorCard(context, doctor);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET: HEADER ATAS ---
  Widget _buildHeader(BuildContext context) {
    return Stack(
      children: [
        // Background Gradient
        Container(
          height: 120, // Tinggi header
          padding: const EdgeInsets.only(top: 50, left: 20, right: 20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.9],
              colors: [Color.fromARGB(255, 47, 174, 233), kLightBlueGradient],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, 5),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Baris Atas: Back Button & Judul
              Row(
                children: [
                  // Tombol Kembali (Back)
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daftar Dokter', 
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- WIDGET: KARTU DOKTER KREATIF ---
  Widget _buildDoctorCard(BuildContext context, Doctor doctor) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DoctorDetailPage(user: user, doctor: doctor),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              // 1. FOTO DOKTER (KOTAK ROUNDED)
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: Colors.blue[50], // Placeholder background
                  image: DecorationImage(
                    image: AssetImage(doctor.foto),
                    fit: BoxFit.cover,
                    onError: (exception, stackTrace) {
                      // Fallback jika gambar error
                    },
                  ),
                ),
                child: doctor.foto.isEmpty 
                  ? const Icon(Icons.person, color: Colors.blue, size: 40) 
                  : null, 
              ),
              
              const SizedBox(width: 16),

              // 2. INFO TENGAH
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.namaDokter,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doctor.spesialisasi,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Badge Pengalaman
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${doctor.yearsExperience} Thn Pengalaman',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 3. HARGA & TOMBOL
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Rp ${(doctor.sessionFee).toStringAsFixed(0)}', // Format 75k
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Book',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}