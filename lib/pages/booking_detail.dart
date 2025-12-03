// Lokasi: lib/pages/booking_detail_page.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // <-- API ASLI
import 'dart:convert'; // Untuk JSON

class BookingDetailPage extends StatefulWidget {
  // Halaman ini menerima data 'Map' hasil 'JOIN' query dari database
  final Map<String, dynamic> bookingData;

  const BookingDetailPage({super.key, required this.bookingData});

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  // --- State untuk API Konversi Uang ---
  // --- KITA PAKAI API ASLI (BUKAN PALSU) ---
  bool _isLoadingAPI = true;
  String _apiError = '';
  double _rateUSD = 0.0;
  double _rateEUR = 0.0;
  double _rateJPY = 0.0;
  
  // --- GANTI DENGAN API KEY KAMU! ---
  final String _apiKey = "fca_live_ublpRSLn6GtEE4ILryjvO6KpwtEvBOIWboEEhV63";

  // --- Ambil data dari Map ---
  late String _kodeBooking;
  late int _totalCost;
  late String _jamBookingWIB; // Misal: "10:00"
  late DateTime _wibTime; // Jam booking dalam format DateTime

  @override
  void initState() {
    super.initState();
    
    // --- Olah data yang diterima ---
    _kodeBooking = widget.bookingData['bookingCode'];
    _totalCost = widget.bookingData['totalBiaya'];
    _jamBookingWIB = widget.bookingData['sesiMulai']; // Ganti jadi sesiMulai
    
    // Kita ubah "10:00" menjadi objek DateTime agar bisa dihitung
    final parts = _jamBookingWIB.split(':');
    final now = DateTime.now();
    _wibTime = DateTime(now.year, now.month, now.day, int.parse(parts[0]), int.parse(parts[1]));

    // Panggil API Konversi Uang (ASLI)
    _fetchConversionRates();
  }

  // --- Fungsi API Konversi Uang (ASLI) ---
  Future<void> _fetchConversionRates() async {
    final url = 'https://api.freecurrencyapi.com/v1/latest?apikey=$_apiKey&base_currency=IDR';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rates = data['data'];
        
        if (rates == null) {
          setState(() { _apiError = 'API Key tidak valid.'; _isLoadingAPI = false; });
          return;
        }

        setState(() {
          _rateUSD = rates['USD'];
          _rateEUR = rates['EUR'];
          _rateJPY = rates['JPY'];
          _isLoadingAPI = false;
        });
      } else {
        setState(() { _apiError = 'Gagal memuat kurs: ${response.statusCode}'; _isLoadingAPI = false; });
      }
    } catch (e) {
      setState(() { _apiError = 'Gagal terhubung. Cek internet Anda.'; _isLoadingAPI = false; });
    }
  }
  
  // --- Fungsi Helper Konversi Waktu ---
  String _formatTime(DateTime time) {
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
  }


  @override
  Widget build(BuildContext context) {
    // --- Hitung Konversi Waktu ---
    final DateTime timeWITA = _wibTime.add(const Duration(hours: 1)); // WIB + 1
    final DateTime timeWIT = _wibTime.add(const Duration(hours: 2));  // WIB + 2
    final DateTime timeLondon = _wibTime.subtract(const Duration(hours: 7)); // WIB - 7
    
    // --- Hitung Konversi Uang ---
    final double totalUSD = _totalCost * _rateUSD;
    final double totalEUR = _totalCost * _rateEUR;
    final double totalJPY = _totalCost * _rateJPY;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Janji Temu'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // --- KARTU #1: INFO UTAMA ---
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kode Booking: $_kodeBooking', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  const Chip(
                    label: Text('Terkonfirmasi', style: TextStyle(color: Colors.white)),
                    backgroundColor: Colors.green,
                  ),
                  const Divider(height: 24),
                  _buildDetailRow(Icons.person, 'Dokter', widget.bookingData['namaDokter']),
                  _buildDetailRow(Icons.pets, 'Pasien', widget.bookingData['namaHewan']),
                  _buildDetailRow(Icons.calendar_today, 'Tanggal', widget.bookingData['tanggalBooking']),
                  _buildDetailRow(Icons.access_time, 'Sesi', '$_jamBookingWIB (Durasi ${widget.bookingData['durasiTotal']} Menit)'),
                  const Divider(height: 24),
                  _buildDetailRow(Icons.receipt, 'Total Biaya', 'Rp $_totalCost'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // --- KARTU #2: KONVERSI WAKTU (Syarat TA #1) ---
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Waktu Sesi (Global)', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  _buildDetailRow(Icons.public, 'WIB (Jakarta)', _formatTime(_wibTime)),
                  _buildDetailRow(Icons.public, 'WITA (Bali)', _formatTime(timeWITA)),
                  _buildDetailRow(Icons.public, 'WIT (Papua)', _formatTime(timeWIT)),
                  _buildDetailRow(Icons.public, 'GMT (London)', _formatTime(timeLondon)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // --- KARTU #3: KONVERSI UANG (Syarat TA #2 + API) ---
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Estimasi Biaya (API)', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  
                  // Tampilkan Loading, Error, atau Hasil
                  _isLoadingAPI
                    ? const Center(child: CircularProgressIndicator())
                    : _apiError.isNotEmpty
                        ? Center(child: Text(_apiError, style: const TextStyle(color: Colors.red)))
                        : Column(
                            children: [
                              _buildDetailRow(Icons.attach_money, 'USD', '\$ ${totalUSD.toStringAsFixed(2)}'),
                              _buildDetailRow(Icons.euro, 'EUR', '€ ${totalEUR.toStringAsFixed(2)}'),
                              _buildDetailRow(Icons.currency_yen, 'JPY', '¥ ${totalJPY.toStringAsFixed(2)}'),
                            ],
                          ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget helper biar rapi
  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.blue, size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.grey)),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}