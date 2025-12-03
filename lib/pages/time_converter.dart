// Lokasi: lib/pages/time_converter_page.dart

import 'dart:async'; // <-- Import 'async' untuk Timer
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // <-- Kita pakai intl untuk format jam (HH:mm:ss)

class TimeConverterPage extends StatefulWidget {
  const TimeConverterPage({super.key});

  @override
  State<TimeConverterPage> createState() => _TimeConverterPageState();
}

class _TimeConverterPageState extends State<TimeConverterPage> {
  // Variabel untuk menyimpan waktu saat ini
  DateTime _currentTime = DateTime.now();
  Timer? _timer; // Variabel untuk timer

  @override
  void initState() {
    super.initState();
    // 1. Set timer agar update '_currentTime' setiap 1 detik
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    // 2. Matikan timer-nya saat halaman ditutup (WAJIB, biar hemat baterai)
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 3. Ambil waktu UTC sebagai patokan
    // (Semua zona waktu dihitung dari UTC)
    final DateTime utcTime = _currentTime.toUtc();

    // 4. Hitung 4 zona waktu yang diminta (sesuai offset UTC)
    final DateTime timeWIB = utcTime.add(const Duration(hours: 7)); // UTC+7
    final DateTime timeWITA = utcTime.add(const Duration(hours: 8)); // UTC+8
    final DateTime timeWIT = utcTime.add(const Duration(hours: 9)); // UTC+9
    final DateTime timeLondon = utcTime.add(const Duration(hours: 0)); // UTC+0 (GMT)

    // 5. Buat format jam (Jam:Menit:Detik)
    final DateFormat formatter = DateFormat('HH:mm:ss');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Konversi Waktu'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Tampilkan jam lokal HP kamu sebagai perbandingan
            const Text(
              'Waktu di HP Anda (Lokal):',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              formatter.format(_currentTime), // Jam lokal
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(height: 32),

            // --- Tampilkan 4 Zona Waktu ---
            
            // 1. WIB
            Card(
              child: ListTile(
                leading: const Text('🇮🇩', style: TextStyle(fontSize: 30)),
                title: const Text('WIB (Jakarta)'),
                subtitle: const Text('UTC+07:00'),
                trailing: Text(
                  formatter.format(timeWIB), // Jam WIB
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            // 2. WITA
            Card(
              child: ListTile(
                leading: const Text('🇮🇩', style: TextStyle(fontSize: 30)),
                title: const Text('WITA (Bali)'),
                subtitle: const Text('UTC+08:00'),
                trailing: Text(
                  formatter.format(timeWITA), // Jam WITA
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            // 3. WIT
            Card(
              child: ListTile(
                leading: const Text('🇮🇩', style: TextStyle(fontSize: 30)),
                title: const Text('WIT (Papua)'),
                subtitle: const Text('UTC+09:00'),
                trailing: Text(
                  formatter.format(timeWIT), // Jam WIT
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            // 4. London
            Card(
              child: ListTile(
                leading: const Text('🇬🇧', style: TextStyle(fontSize: 30)),
                title: const Text('London (GMT)'),
                subtitle: const Text('UTC+00:00'),
                trailing: Text(
                  formatter.format(timeLondon), // Jam London
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}