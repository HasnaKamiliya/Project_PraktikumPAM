// Lokasi: lib/pages/currency_converter_page.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Package untuk panggil API
import 'dart:convert'; // Package untuk 'jsonDecode'

class CurrencyConverterPage extends StatefulWidget {
  final int totalCostIDR; // Menerima total biaya (misal: 200000)
  final String bookingCode; // Menerima kode booking (misal: "BKN-123")

  const CurrencyConverterPage({
    super.key,
    required this.totalCostIDR,
    required this.bookingCode,
  });

  @override
  State<CurrencyConverterPage> createState() => _CurrencyConverterPageState();
}

class _CurrencyConverterPageState extends State<CurrencyConverterPage> {
  // --- GANTI DENGAN API KEY KAMU! ---
  final String _apiKey = "fca_live_ublpRSLn6GtEE4ILryjvO6KpwtEvBOIWboEEhV63"; 
  
  // Variabel untuk menyimpan hasil & status
  bool _isLoading = true;
  String _error = '';
  double _rateUSD = 0.0;
  double _rateEUR = 0.0;
  double _rateJPY = 0.0;

  @override
  void initState() {
    super.initState();
    // Panggil API saat halaman pertama kali dibuka
    _fetchConversionRates();
  }

  // Fungsi untuk memanggil API
  Future<void> _fetchConversionRates() async {
    
    // 1. GANTI URL-NYA
    // URL lama (salah): 'https://v6.exchangerate-api.com/v6/$_apiKey/latest/IDR'
    // URL BARU (untuk FreeCurrencyAPI):
    final url = 'https://api.freecurrencyapi.com/v1/latest?apikey=$_apiKey&base_currency=IDR';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // 2. GANTI STRUKTUR JSON-NYA
        // JSON lama (salah): data['conversion_rates']
        // JSON BARU (untuk FreeCurrencyAPI):
        final rates = data['data']; 
        
        if (rates == null) {
          // Jika API key-nya nggak valid
          setState(() {
            _error = 'Gagal memuat data: API Key tidak valid.';
            _isLoading = false;
          });
          return;
        }

        setState(() {
          _rateUSD = rates['USD'];
          _rateEUR = rates['EUR'];
          _rateJPY = rates['JPY'];
          _isLoading = false;
        });
      } else {
        // Error 404, 403, 500, dll.
        setState(() {
          _error = 'Gagal memuat data: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      // Error (tidak ada internet, dll)
      setState(() {
        _error = 'Gagal terhubung. Cek koneksi internet Anda.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Hitung total biaya yang sudah dikonversi
    final double totalUSD = widget.totalCostIDR * _rateUSD;
    final double totalEUR = widget.totalCostIDR * _rateEUR;
    final double totalJPY = widget.totalCostIDR * _rateJPY;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Konversi Biaya (API)'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Info Biaya Asli ---
            Text(
              'Kode Booking: ${widget.bookingCode}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Total Biaya Asli:',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(
              'Rp ${widget.totalCostIDR}',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(height: 32),

            // --- Tampilkan Loading atau Hasil ---
            _isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : _error.isNotEmpty
                    ? Center(
                        child: Text(
                          _error,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estimasi Biaya Konversi:',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          
                          // --- 3 Mata Uang (Syarat TA) ---
                          // 1. USD
                          Card(
                            child: ListTile(
                              leading: const Text('🇺🇸', style: TextStyle(fontSize: 30)),
                              title: const Text('Dolar AS (USD)'),
                              subtitle: Text(
                                // .toStringAsFixed(2) -> 2 angka di belakang koma
                                '\$ ${totalUSD.toStringAsFixed(2)}', 
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black
                                ),
                              ),
                            ),
                          ),
                          // 2. EUR
                          Card(
                            child: ListTile(
                              leading: const Text('🇪🇺', style: TextStyle(fontSize: 30)),
                              title: const Text('Euro (EUR)'),
                              subtitle: Text(
                                '€ ${totalEUR.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black
                                ),
                              ),
                            ),
                          ),
                          // 3. JPY
                          Card(
                            child: ListTile(
                              leading: const Text('🇯🇵', style: TextStyle(fontSize: 30)),
                              title: const Text('Yen Jepang (JPY)'),
                              subtitle: Text(
                                '¥ ${totalJPY.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
          ],
        ),
      ),
    );
  }
}