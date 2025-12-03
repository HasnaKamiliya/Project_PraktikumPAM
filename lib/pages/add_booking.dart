// Lokasi: lib/pages/booking_page.dart
// (Versi Final: Jurus Tipu + Logika Slot + Logika Lembur)

import 'package:flutter/material.dart';
// HAPUS: import 'package:intl/intl.dart';
import 'package:project/helpers/database.dart';
import 'package:project/models/booking_model.dart';
import 'package:project/models/doctor_model.dart';
import 'package:project/models/pet_model.dart';
import 'package:project/models/schedule_model.dart';
import 'package:project/models/user_model.dart';
import 'package:project/pages/currency_converter.dart'; // <-- Sesuaikan nama file
import 'package:project/pages/add_pet.dart';
import 'package:project/helpers/notification.dart'; // <-- Sesuaikan nama file

class BookingPage extends StatefulWidget {
  final User user;
  final Doctor doctor;
  final List<Schedule> schedules;

  const BookingPage({
    super.key,
    required this.user,
    required this.doctor,
    required this.schedules,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _formKey = GlobalKey<FormState>();

  late Future<List<Pet>> _petsFuture;
  Pet? _selectedPet;
  // KITA TETAP BUTUH INI untuk validasi
  Schedule? _selectedSchedule;
  String? _selectedSlot;
  int _selectedDuration = 30;
  List<String> _availableSlots = [];
  final _dateController = TextEditingController(); // Ini akan kita KETIK
  bool _isLoading = false;

  // Kamus Hari (INI PENTING)
  final Map<int, String> _kamusHari = {
    1: 'Senin',
    2: 'Selasa',
    3: 'Rabu',
    4: 'Kamis',
    5: 'Jumat',
    6: 'Sabtu',
    7: 'Minggu',
  };

  @override
  void initState() {
    super.initState();
    _petsFuture = DatabaseHelper.instance.getPetsForUser(widget.user.id!);
  }

  // --- (Fungsi _stringToMinutes, _minutesToString biarkan sama) ---
  int _stringToMinutes(String timeString) {
    final parts = timeString.split(':');
    return (int.parse(parts[0]) * 60) + int.parse(parts[1]);
  }

  String _minutesToString(int minutes) {
    final int hour = minutes ~/ 60;
    final int minute = minutes % 60;
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  // --- (Fungsi _generateSlots biarkan sama) ---
  void _generateSlots() {
    if (_selectedSchedule == null) return;
    int start = _stringToMinutes(_selectedSchedule!.jamMulai);
    int end = _stringToMinutes(_selectedSchedule!.jamSelesai);
    List<String> slots = [];
    for (int i = start; i < end; i += 30) {
      slots.add(_minutesToString(i));
    }
    setState(() {
      _availableSlots = slots;
      _selectedSlot = null;
    });
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  // --- FUNGSI _selectDate (KALENDER) KITA HAPUS TOTAL ---

  // --- GANTI TOTAL FUNGSI _saveBooking DENGAN INI ---
  void _saveBooking() async {
    // 1. Validasi awal diubah
    if (_formKey.currentState!.validate()) {
      // Cek manual _selectedPet dan _selectedSlot
      if (_selectedPet == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Harap pilih hewan peliharaan.')),
        );
        return;
      }
      if (_selectedSlot == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Harap pilih sesi awal.')));
        return;
      }

      // --- 2. VALIDASI TANGGAL (DARI TEKS) ---
      DateTime? selectedDate; // Kita buat variabel 'selectedDate' LOKAL di sini
      try {
        // Coba 'parse' teks dari controller
        selectedDate = DateTime.parse(_dateController.text); // "YYYY-MM-DD"
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Format tanggal salah! Harap gunakan YYYY-MM-DD.'),
          ),
        );
        return;
      }

      final String selectedDayName = _kamusHari[selectedDate.weekday] ?? '';
      final scheduleForSelectedDay = widget.schedules.firstWhere(
        (schedule) => schedule.hari == selectedDayName,
        orElse: () =>
            Schedule(doctorId: 0, hari: '', jamMulai: '', jamSelesai: ''),
      );

      if (scheduleForSelectedDay.hari.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Dokter tidak praktek di hari $selectedDayName.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      // --- (AKHIR VALIDASI TANGGAL) ---

      // Baru kita set loading
      setState(() => _isLoading = true);

      try {
        // --- 3. VALIDASI JAM LEMBUR (Logika Revisimu) ---
        final int startSlotMinutes = _stringToMinutes(_selectedSlot!);
        final int endScheduleMinutes = _stringToMinutes(
          scheduleForSelectedDay.jamSelesai,
        );
        final int bookingEndTimeMinutes = startSlotMinutes + _selectedDuration;

        if (bookingEndTimeMinutes > endScheduleMinutes) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Gagal. Durasi $_selectedDuration menit melewati jam tutup dokter (${scheduleForSelectedDay.jamSelesai}).',
              ),
              backgroundColor: Colors.orange,
            ),
          );
          setState(() => _isLoading = false);
          return;
        }
        // --- AKHIR VALIDASI JAM LEMBUR ---

        // --- 4. VALIDASI SLOT PENUH (Masih sama) ---
        int numSlots = _selectedDuration ~/ 30;
        List<String> slotsToBook = [];
        for (int i = 0; i < numSlots; i++) {
          int slotTime = startSlotMinutes + (i * 30);
          slotsToBook.add(_minutesToString(slotTime));
        }

        bool allSlotsAvailable = true;
        String failedSlot = '';
        for (String slot in slotsToBook) {
          final isFree = await DatabaseHelper.instance.isSlotAvailable(
            widget.doctor.id!,
            _dateController.text, // "YYYY-MM-DD"
            slot,
          );
          if (!isFree) {
            allSlotsAvailable = false;
            failedSlot = slot;
            break;
          }
        }

        if (allSlotsAvailable) {
          // --- 5. SIMPAN KE DATABASE ---
          String bookingCode =
              'BKN-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}'; // Buat 1 kode unik

          for (String slot in slotsToBook) {
            Booking newBooking = Booking(
              userId: widget.user.id!,
              doctorId: widget.doctor.id!,
              petId: _selectedPet!.id!,
              tanggalBooking: _dateController.text,
              jamBooking: slot,
              bookingCode: bookingCode, // <-- Masukkan kode yang SAMA
            );
            await DatabaseHelper.instance.addBooking(newBooking);
          }
          int basePricePerSlot = 100000;
          int totalCost = numSlots * basePricePerSlot;

          // Tembak Notifikasi Asli
          NotificationHelper.instance.showNotification(
            id: DateTime.now().millisecondsSinceEpoch % 100000, // ID unik
            title: 'Booking Berhasil!',
            body: 'Janji temu Anda ($bookingCode) telah dikonfirmasi.',
          );

          if (!mounted) return;
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => AlertDialog(
              title: const Text('Booking Berhasil!'),
              content: Text(
                'Kode Booking Anda:\n$bookingCode\n\nTotal Biaya:\nRp $totalCost',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    // --- INI TOMBOL API YANG KITA SAMBUNGKAN ---
                    Navigator.pop(ctx); // Tutup dialog
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CurrencyConverterPage(
                          // <-- Arahkan ke file-mu
                          totalCostIDR: totalCost,
                          bookingCode: bookingCode,
                        ),
                      ),
                    );
                  },
                  child: Text('Konversi Biaya (API)'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: Text('OK'),
                ),
              ],
            ),
          );
        } else {
          // ... (Logika Error Slot Penuh) ...
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal booking. Slot jam $failedSlot sudah penuh.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        print(e);
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Booking Dr. ${widget.doctor.namaDokter}')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            // ... (Dropdown Pilih Hewan biarkan sama) ...
            FutureBuilder<List<Pet>>(
              future: _petsFuture,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.data!.isEmpty) {
                  return Row(
                    children: [
                      const Expanded(child: Text('Anda belum punya hewan. ')),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  AddPetPage(user: widget.user),
                            ),
                          ).then((_) {
                            setState(() {
                              _petsFuture = DatabaseHelper.instance
                                  .getPetsForUser(widget.user.id!);
                            });
                          });
                        },
                        child: const Text('Tambah di sini'),
                      ),
                    ],
                  );
                }
                return DropdownButtonFormField<Pet>(
                  decoration: const InputDecoration(
                    labelText: 'Pilih Hewan Peliharaan',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedPet,
                  items: snapshot.data!.map((pet) {
                    return DropdownMenuItem<Pet>(
                      value: pet,
                      child: Text(pet.namaHewan),
                    );
                  }).toList(),
                  onChanged: (Pet? newValue) {
                    setState(() {
                      _selectedPet = newValue;
                    });
                  },
                  validator: (value) =>
                      value == null ? 'Wajib pilih hewan' : null,
                );
              },
            ),
            const SizedBox(height: 16),

            // --- INI YANG DIUBAH ---
            TextFormField(
              controller: _dateController,
              decoration: const InputDecoration(
                labelText: 'Pilih Tanggal',
                hintText: 'Ketik manual: YYYY-MM-DD', // <-- Hint baru
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
              ),
              readOnly: false, // <-- Jadi BISA diketik
              onTap: null, // <-- Hapus fungsi 'onTap'
              // Tambahkan 'onChanged' untuk trigger slot
              onChanged: (value) {
                // Reset slot setiap kali mengetik
                setState(() {
                  _availableSlots = [];
                  _selectedSlot = null;
                });

                // Cek jika formatnya YYYY-MM-DD
                if (value.length == 10) {
                  try {
                    DateTime parsedDate = DateTime.parse(value);
                    String dayName = _kamusHari[parsedDate.weekday] ?? '';

                    // Cek apakah hari itu valid
                    if (widget.schedules.any((s) => s.hari == dayName)) {
                      _selectedSchedule = widget.schedules.firstWhere(
                        (s) => s.hari == dayName,
                      );
                      _generateSlots(); // Buat slot
                    }
                  } catch (e) {
                    // Biarkan (format salah, slot tetap kosong)
                  }
                }
              },
              validator: (value) => value == null || value.isEmpty
                  ? 'Wabajib pilih tanggal'
                  : null,
            ),

            // --- AKHIR PERUBAHAN ---
            const SizedBox(height: 16),

            // Dropdown "Pilih Sesi" (akan muncul jika slot ada)
            if (_availableSlots.isNotEmpty)
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Pilih Sesi Awal',
                  border: OutlineInputBorder(),
                ),
                value: _selectedSlot,
                items: _availableSlots.map((slot) {
                  return DropdownMenuItem<String>(
                    value: slot,
                    child: Text(slot),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedSlot = newValue;
                  });
                },
                validator: (value) => value == null ? 'Wajib pilih sesi' : null,
              ),

            // Tampilkan pesan jika hari tidak valid
            if (_dateController.text.length == 10 && _availableSlots.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'Dokter tidak praktek di hari ini, atau format tanggal salah.',
                  style: TextStyle(color: Colors.red[700]),
                ),
              ),

            const SizedBox(height: 16),
            // ... (Dropdown Durasi biarkan sama) ...
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(
                labelText: 'Pilih Durasi',
                border: OutlineInputBorder(),
              ),
              value: _selectedDuration,
              items: const [
                DropdownMenuItem<int>(
                  value: 30,
                  child: Text('30 Menit (1 Slot)'),
                ),
                DropdownMenuItem<int>(
                  value: 60,
                  child: Text('60 Menit (2 Slot)'),
                ),
                DropdownMenuItem<int>(
                  value: 90,
                  child: Text('90 Menit (3 Slot)'),
                ),
              ],
              onChanged: (int? newValue) {
                setState(() {
                  _selectedDuration = newValue ?? 30;
                });
              },
            ),
            const SizedBox(height: 32),
            // ... (Tombol Simpan biarkan sama) ...
            ElevatedButton(
              onPressed: _isLoading ? null : _saveBooking,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Konfirmasi Janji Temu'),
            ),
          ],
        ),
      ),
    );
  }
}
