// Lokasi: lib/pages/home_content.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import 'package:project/helpers/database.dart';
import 'package:project/models/user_model.dart';
import 'package:project/pages/doctor_list.dart';
import 'package:project/pages/add_pet.dart';
import 'package:project/pages/visit.dart';
import 'package:project/pages/health_article.dart'; 
import 'package:project/pages/booking_detail.dart';

// --- Warna & Style ---
const Color kPrimaryBlue = Color(0xFF4A49FF);
const Color kBackground = Color(0xFFF9F9F9);
const Color kTextDark = Color(0xFF1F2029);
const Color kTextLight = Color(0xFF7B7F9E);
const Color kOrange = Color(0xFFFF9800);
const Color kTealDark = Color(0xFF00897B);

class LocalArticle {
  final String title;
  final String imageUrl;
  final String category;
  final String sourceUrl;
  final String description;

  LocalArticle({required this.title, required this.imageUrl, required this.category, required this.sourceUrl, required this.description});

  factory LocalArticle.fromJson(Map<String, dynamic> json) {
    return LocalArticle(
      title: json['title'] ?? 'Tips Kesehatan',
      imageUrl: json['image_url'] ?? json['urlToImage'] ?? 'https://placehold.co/600x400/png?text=HaloVet',
      category: json['category'] ?? 'Umum',
      sourceUrl: json['source_link'] ?? json['url'] ?? '',
      description: json['content'] ?? json['description'] ?? '',
    );
  }
}

class HomeContentPage extends StatefulWidget {
  final User user;
  const HomeContentPage({super.key, required this.user});

  @override
  State<HomeContentPage> createState() => _HomeContentPageState();
}

class _HomeContentPageState extends State<HomeContentPage> {
  late Future<List<LocalArticle>> _articlesFuture;
  late Future<List<Map<String, dynamic>>> _upcomingBookingFuture;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _upcomingBookingFuture = DatabaseHelper.instance.getGroupedBookingsForUser(widget.user.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Ambil nama depan user
    final firstName = widget.user.namaLengkap.split(' ').first;

    return RefreshIndicator(
      onRefresh: () async => _refreshData(),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: AppBar(
          // [PERBAIKAN] Hapus 'const' dan gunakan interpolasi string
          title: Text(
            'Halo, $firstName', 
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFF81D4FA), // Warna Biru Muda sesuai request
          elevation: 0,
          automaticallyImplyLeading: false, // Hilangkan tombol back default

        ),
        body: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),
              _buildMenuGrid(),
              const SizedBox(height: 30),
              _buildUpcomingAppointment(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widgets ---

  Widget _buildMenuGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          _buildMenuButton('Vet', Icons.medical_services, kPrimaryBlue, () => Navigator.push(context, MaterialPageRoute(builder: (c) => DoctorsListPage(user: widget.user)))),
          _buildMenuButton('Add Pet', Icons.pets, kOrange, () => Navigator.push(context, MaterialPageRoute(builder: (c) => AddPetPage(user: widget.user)))),
          _buildMenuButton('Article', Icons.calendar_today, kTealDark, () => Navigator.push(context, MaterialPageRoute(builder: (c) => ArtikelListScreen()))),
          _buildMenuButton('Clinic', Icons.location_on, Colors.redAccent, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const VisitClinicPage()))),
        ],
      ),
    );
  }

  Widget _buildMenuButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 65, height: 65,
            decoration: BoxDecoration(
              color: Colors.white, 
              borderRadius: BorderRadius.circular(18), 
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
              ]
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: kTextLight)),
        ],
      ),
    );
  }

  Widget _buildUpcomingAppointment() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _upcomingBookingFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: kBackground, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.calendar_today_rounded, color: Colors.grey),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Belum ada jadwal", style: TextStyle(fontWeight: FontWeight.bold, color: kTextDark)),
                      Text("Yuk booking dokter untuk cek kesehatan anabul!", style: TextStyle(fontSize: 12, color: kTextLight)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        final booking = snapshot.data!.first;
        
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Jadwal Terdekat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kTextDark)),
                ],
              ),
              const SizedBox(height: 8),
              
              GestureDetector(
                onTap: () { Navigator.push(context, MaterialPageRoute(builder: (c) => BookingDetailPage(bookingData: booking))); },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [kTealDark, Color(0xFF00695C)]), 
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: kTealDark.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 5))],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                child: const CircleAvatar(radius: 20, backgroundColor: Colors.white, child: Icon(Icons.person, color: kTealDark)),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Drh. ${booking['namaDokter']}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                  const SizedBox(height: 2),
                                  Text("${booking['spesialisasi'] ?? 'Dokter Hewan'}", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                ],
                              )
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                            child: const Text("Confirmed", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.black.withOpacity(0.15), borderRadius: BorderRadius.circular(16)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildInfoChip(Icons.calendar_today, booking['tanggalBooking']),
                            Container(width: 1, height: 20, color: Colors.white24),
                            _buildInfoChip(Icons.access_time, booking['sesiMulai']),
                            Container(width: 1, height: 20, color: Colors.white24),
                            _buildInfoChip(Icons.pets, booking['namaHewan']),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 14),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }
}