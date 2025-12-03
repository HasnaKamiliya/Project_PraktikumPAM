

import 'package:flutter/material.dart';
import 'package:project/helpers/database.dart';
import 'package:project/models/booking_model.dart';
import 'package:project/models/doctor_model.dart';
import 'package:project/models/pet_model.dart';
import 'package:project/models/schedule_model.dart';
import 'package:project/models/user_model.dart';
import 'package:project/pages/currency_converter.dart'; 
import 'package:project/pages/add_pet.dart';
import 'package:project/helpers/notification.dart'; 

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
  Schedule? _selectedSchedule;
  String? _selectedSlot;
  int _selectedDuration = 30;
  List<String> _availableSlots = [];
  final _dateController = TextEditingController(); // Ini akan kita KETIK
  bool _isLoading = false;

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

 
  void _saveBooking() async {
    if (_formKey.currentState!.validate()) {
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

      DateTime? selectedDate; 
      try {
        selectedDate = DateTime.parse(_dateController.text); 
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
      
      setState(() => _isLoading = true);

      try {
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
          String bookingCode =
              'BKN-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}'; // Buat 1 kode unik

          for (String slot in slotsToBook) {
            Booking newBooking = Booking(
              userId: widget.user.id!,
              doctorId: widget.doctor.id!,
              petId: _selectedPet!.id!,
              tanggalBooking: _dateController.text,
              jamBooking: slot,
              bookingCode: bookingCode, 
            );
            await DatabaseHelper.instance.addBooking(newBooking);
          }
          int basePricePerSlot = 100000;
          int totalCost = numSlots * basePricePerSlot;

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
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CurrencyConverterPage(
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

            TextFormField(
              controller: _dateController,
              decoration: const InputDecoration(
                labelText: 'Pilih Tanggal',
                hintText: 'Ketik manual: YYYY-MM-DD', 
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
              ),
              readOnly: false, 
              onTap: null, 
              onChanged: (value) {
                setState(() {
                  _availableSlots = [];
                  _selectedSlot = null;
                });

                if (value.length == 10) {
                  try {
                    DateTime parsedDate = DateTime.parse(value);
                    String dayName = _kamusHari[parsedDate.weekday] ?? '';

                    if (widget.schedules.any((s) => s.hari == dayName)) {
                      _selectedSchedule = widget.schedules.firstWhere(
                        (s) => s.hari == dayName,
                      );
                      _generateSlots(); 
                    }
                  } catch (e) {
                  }
                }
              },
              validator: (value) => value == null || value.isEmpty
                  ? 'Wabajib pilih tanggal'
                  : null,
            ),

            const SizedBox(height: 16),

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

            if (_dateController.text.length == 10 && _availableSlots.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'Dokter tidak praktek di hari ini, atau format tanggal salah.',
                  style: TextStyle(color: Colors.red[700]),
                ),
              ),

            const SizedBox(height: 16),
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
