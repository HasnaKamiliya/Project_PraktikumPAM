// Lokasi: lib/pages/booking_detail_page.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Import HTTP untuk API
import 'dart:convert'; // Import JSON decoder

// --- DEFINISI WARNA ---
const Color kTealDark = Color(0xFF00897B);
const Color kOrange = Color(0xFFFF9800);
const Color kTextDark = Color(0xFF333333);
const Color kBackground = Color(0xFFF5F7FA);
const Color kBlueMedium = Color(0xFF2196F3);    


class BookingDetailPage extends StatefulWidget {
  // Halaman ini menerima data 'Map' hasil 'JOIN' query dari database
  final Map<String, dynamic> bookingData;

  const BookingDetailPage({super.key, required this.bookingData});

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  late String _kodeBooking;
  late double _totalCost; 
  late String _jamBookingWIB; 

  // --- STATE UNTUK API CURRENCY ---
  bool _isLoadingAPI = true;
  String _apiError = '';
  double _rateUSD = 0.0;
  double _rateEUR = 0.0;
  double _rateJPY = 0.0;
  
  // API Key (FreeCurrencyAPI)
  final String _apiKey = "fca_live_ublpRSLn6GtEE4ILryjvO6KpwtEvBOIWboEEhV63";

  @override
  void initState() {
    super.initState();
    _kodeBooking = widget.bookingData['bookingCode'];
    // Gunakan 'as num' lalu '.toDouble()' agar aman
    _totalCost = (widget.bookingData['totalBiaya'] as num).toDouble();
    _jamBookingWIB = widget.bookingData['sesiMulai']; 
    
    // Panggil API saat halaman dibuka
    _fetchConversionRates();
  }

  // Fungsi Fetch API
  Future<void> _fetchConversionRates() async {
    final url = 'https://api.freecurrencyapi.com/v1/latest?apikey=$_apiKey&base_currency=IDR';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rates = data['data'];
        
        if (rates == null) {
          if (mounted) setState(() { _apiError = 'Data API kosong.'; _isLoadingAPI = false; });
          return;
        }

        if (mounted) {
          setState(() {
            _rateUSD = (rates['USD'] as num).toDouble();
            _rateEUR = (rates['EUR'] as num).toDouble();
            _rateJPY = (rates['JPY'] as num).toDouble();
            _isLoadingAPI = false;
          });
        }
      } else {
        if (mounted) setState(() { _apiError = 'Gagal memuat: ${response.statusCode}'; _isLoadingAPI = false; });
      }
    } catch (e) {
      if (mounted) setState(() { _apiError = 'Gagal terhubung. Cek internet.'; _isLoadingAPI = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Hitung Konversi
    final double totalUSD = _totalCost * _rateUSD;
    final double totalEUR = _totalCost * _rateEUR;
    final double totalJPY = _totalCost * _rateJPY;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text('Detail Janji Temu', style: TextStyle(color: kTextDark, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: kTextDark),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          // --- KARTU #1: TIKET BOOKING ---
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))
              ]
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Hijau
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: kTealDark,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("E-Ticket", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                        child: const Text("Confirmed", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                ),
                
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      // Kode Booking Besar
                      Text(_kodeBooking, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: kTextDark)),
                      const SizedBox(height: 4),
                      const Text("Tunjukkan kode ini saat di klinik", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      
                      const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Divider()),

                      _buildDetailRow(Icons.person, 'Dokter', widget.bookingData['namaDokter']),
                      if(widget.bookingData['spesialisasi'] != null)
                         _buildDetailRow(Icons.verified_user, 'Spesialis', widget.bookingData['spesialisasi']),
                      
                      _buildDetailRow(Icons.pets, 'Pasien', widget.bookingData['namaHewan']),
                      _buildDetailRow(Icons.calendar_today, 'Tanggal', widget.bookingData['tanggalBooking']),
                      _buildDetailRow(Icons.access_time, 'Sesi', '$_jamBookingWIB (Durasi ${widget.bookingData['durasiTotal']} Menit)'),
                      
                      const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Divider(height: 1, color: kOrange)),
                      
                      // Total Biaya
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total Biaya", style: TextStyle(fontSize: 16, color: Colors.grey)),
                          Text(
                            'Rp ${_totalCost.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kOrange),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),

          // --- KARTU #2: ESTIMASI MATA UANG ASING (API) ---
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))
              ]
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.currency_exchange, color: kBlueMedium),
                    SizedBox(width: 10),
                    Text("Estimasi Mata Uang Asing", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kTextDark)),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Tampilan Kondisional (Loading / Error / Data)
                _isLoadingAPI 
                  ? const Center(child: Padding(
                      padding: EdgeInsets.all(10.0),
                      child: CircularProgressIndicator(),
                    ))
                  : _apiError.isNotEmpty 
                      ? Center(child: Text(_apiError, style: const TextStyle(color: Colors.red)))
                      : Column(
                          children: [
                            _buildDetailRow(Icons.attach_money, 'USD', '\$ ${totalUSD.toStringAsFixed(2)}'),
                            _buildDetailRow(Icons.euro, 'EUR', '€ ${totalEUR.toStringAsFixed(2)}'),
                            _buildDetailRow(Icons.currency_yen, 'JPY', '¥ ${totalJPY.toStringAsFixed(0)}'),
                            const SizedBox(height: 8),
                            const Text(
                              "* Kurs live dari FreeCurrencyAPI", 
                              style: TextStyle(fontSize: 10, color: Colors.grey, fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
              ],
            ),
          ),

          const SizedBox(height: 30),
          
          // Tombol Kembali
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: kTealDark),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text("Kembali", style: TextStyle(color: kTealDark, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: kTealDark, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kTextDark)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}