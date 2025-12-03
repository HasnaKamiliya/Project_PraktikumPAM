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
import 'package:project/pages/health_article.dart'; // Model Article ada di sini atau buat lokal
import 'package:project/pages/booking_detail.dart';

// --- Warna & Style ---
const Color kPrimaryBlue = Color(0xFF4A49FF);
const Color kBackground = Color(0xFFF9F9F9);
const Color kTextDark = Color(0xFF1F2029);
const Color kTextLight = Color(0xFF7B7F9E);
const Color kOrange = Color(0xFFFF9800);
const Color kTealDark = Color(0xFF00897B);

// Jika Model Article belum ada di file terpisah, bisa taruh sini atau import
// Asumsi: Article ada di health_article.dart atau dibuat lokal di sini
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
  String _currentAddress = 'Mencari Lokasi...';
  bool _isLocationLoading = true;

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
    return RefreshIndicator(
      onRefresh: () async => _refreshData(),
      child: Scaffold(
        backgroundColor: kBackground,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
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
  Widget _buildHeader() {
    final firstName = widget.user.namaLengkap.split(' ').first;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(bottom: 16),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Halo, $firstName', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kTextDark)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                decoration: BoxDecoration(color: kBackground, borderRadius: BorderRadius.circular(12)),
                child: const TextField(
                  decoration: InputDecoration(
                    hintText: 'Cari dokter, atau info kesehatan...',
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                    prefixIcon: Icon(Icons.search, color: kTextLight),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildMenuGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMenuButton('Dokter', Icons.medical_services, kPrimaryBlue, () => Navigator.push(context, MaterialPageRoute(builder: (c) => DoctorsListPage(user: widget.user)))),
          _buildMenuButton('Add Hewan', Icons.pets, kOrange, () => Navigator.push(context, MaterialPageRoute(builder: (c) => AddPetPage(user: widget.user)))),
          _buildMenuButton('Booking', Icons.calendar_today, Colors.teal, () => Navigator.push(context, MaterialPageRoute(builder: (c) => DoctorsListPage(user: widget.user)))),
          _buildMenuButton('Visit', Icons.location_on, Colors.redAccent, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const VisitClinicPage()))),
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
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))]),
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
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
              child: const Row(children: [Icon(Icons.calendar_today_outlined, color: Colors.grey), SizedBox(width: 12), Text("Belum ada janji temu mendatang.", style: TextStyle(color: Colors.grey))]),
            ),
          );
        }
        final booking = snapshot.data!.first;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Janji Temu Mendatang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kTextDark)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: kPrimaryBlue, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: kPrimaryBlue.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]),
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Row(children: [const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white)), const SizedBox(width: 12), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Drh. ${booking['namaDokter']}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)), const SizedBox(height: 2), Text("Pasien: ${booking['namaHewan']}", style: const TextStyle(color: Colors.white70, fontSize: 12))])]),
                    InkWell(onTap: () { Navigator.push(context, MaterialPageRoute(builder: (c) => BookingDetailPage(bookingData: booking))); }, child: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16))
                  ]),
                  const SizedBox(height: 16),
                  Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.black.withOpacity(0.1), borderRadius: BorderRadius.circular(16)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                    Row(children: [const Icon(Icons.calendar_today, color: Colors.white, size: 16), const SizedBox(width: 8), Text(booking['tanggalBooking'], style: const TextStyle(color: Colors.white, fontSize: 12))]),
                    Row(children: [const Icon(Icons.access_time, color: Colors.white, size: 16), const SizedBox(width: 8), Text(booking['sesiMulai'], style: const TextStyle(color: Colors.white, fontSize: 12))]),
                  ]))
                ]),
              ),
            ],
          ),
        );
      },
    );
  }
}