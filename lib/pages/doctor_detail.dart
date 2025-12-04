// Lokasi: lib/pages/doctor_detail.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:project/helpers/database.dart';
import 'package:project/models/doctor_model.dart';
import 'package:project/models/schedule_model.dart';
import 'package:project/models/user_model.dart';
import 'package:project/pages/add_booking.dart'; 

const Color kOrange = Color(0xFFFF9800);       
const Color kLightBlueGradient = Color(0xFF81D4FA);
const Color kTealColor = Color(0xFF00BFA5); 
const Color kTealDark = Color(0xFF00897B); 
const Color kTextDark = Color(0xFF1F2029); 
const Color kTextLight = Color(0xFF7B7F9E);

class DoctorDetailPage extends StatefulWidget {
  final Doctor doctor;
  final User user;

  const DoctorDetailPage({
    super.key,
    required this.doctor,
    required this.user,
  });

  @override
  State<DoctorDetailPage> createState() => _DoctorDetailPageState();
}

class _DoctorDetailPageState extends State<DoctorDetailPage> {
  late Future<List<Schedule>> _scheduleFuture;
  
  List<Map<String, dynamic>> _availableDates = []; 
  Map<String, dynamic>? _selectedDateMap; 
  
  // UBAH 1: Gunakan List untuk Multi-Select
  List<String> _selectedTimeSlots = []; 
  
  final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  void _loadSchedules() {
    if (widget.doctor.id != null) {
      _scheduleFuture = DatabaseHelper.instance.getSchedulesForDoctor(widget.doctor.id!).then((schedules) {
        _generateAvailableDates(schedules);
        return schedules;
      });
    }
  }

  void _generateAvailableDates(List<Schedule> schedules) {
    if (schedules.isEmpty) return;

    final Map<String, int> dayMap = {
      'Senin': 1, 'Selasa': 2, 'Rabu': 3, 'Kamis': 4, 
      'Jumat': 5, 'Sabtu': 6, 'Minggu': 7
    };

    List<Map<String, dynamic>> dates = [];
    DateTime today = DateTime.now();

    for (int i = 0; i < 14; i++) {
      DateTime date = today.add(Duration(days: i));
      int weekday = date.weekday;

      try {
        var schedule = schedules.firstWhere((s) => dayMap[s.hari] == weekday);
        dates.add({
          'dateObj': date, 
          'dayName': DateFormat('EEE').format(date), 
          'dayNameID': schedule.hari, 
          'dateNum': DateFormat('d').format(date), 
          'fullDate': DateFormat('yyyy-MM-dd').format(date), 
          'schedule': schedule, 
        });
      } catch (e) {
        // Skip
      }
    }

    if (mounted) {
      setState(() {
        _availableDates = dates;
        if (_availableDates.isNotEmpty) {
           _selectedDateMap = _availableDates.first;
        }
      });
    }
  }

  List<String> _generateTimeSlots(Schedule schedule) {
    try {
      int startHour = int.parse(schedule.jamMulai.split(':')[0]);
      int endHour = int.parse(schedule.jamSelesai.split(':')[0]);
      List<String> slots = [];

      for (int i = startHour; i < endHour; i++) {
        slots.add('${i.toString().padLeft(2, '0')}:00');
        slots.add('${i.toString().padLeft(2, '0')}:30');
      }
      return slots;
    } catch (e) {
      return [];
    }
  }

  // UBAH 2: Logika "Tidak Boleh Loncat"
  void _handleTimeSlotTap(String slot) {
    setState(() {
      // A. Jika slot sudah dipilih, batalkan pilihan (dan reset semua biar aman/mudah)
      if (_selectedTimeSlots.contains(slot)) {
        _selectedTimeSlots.clear(); 
        _selectedTimeSlots.add(slot); // Atau biarkan jadi single select lagi
      } 
      // B. Jika belum ada yang dipilih, langsung tambah
      else if (_selectedTimeSlots.isEmpty) {
        _selectedTimeSlots.add(slot);
      } 
      // C. Jika sudah ada isinya, cek urutan
      else {
        // Konversi ke menit agar mudah dibandingan
        int newTime = _timeToMinutes(slot);
        
        // Cari nilai min dan max dari slot yang sudah dipilih
        List<int> existingTimes = _selectedTimeSlots.map((e) => _timeToMinutes(e)).toList();
        existingTimes.sort();
        
        int minTime = existingTimes.first;
        int maxTime = existingTimes.last;

        // Cek apakah slot baru tepat SEBELUM slot pertama (selisih 30 menit)
        bool isBefore = (minTime - newTime) == 30;
        // Cek apakah slot baru tepat SETELAH slot terakhir (selisih 30 menit)
        bool isAfter = (newTime - maxTime) == 30;

        if (isBefore || isAfter) {
          _selectedTimeSlots.add(slot);
          // Urutkan list string agar tampilan rapi "10:00, 10:30, 11:00"
          _selectedTimeSlots.sort((a, b) => _timeToMinutes(a).compareTo(_timeToMinutes(b)));
        } else {
          // Jika loncat (user klik jam jauh), reset dan mulai seleksi baru
          _selectedTimeSlots.clear();
          _selectedTimeSlots.add(slot);
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Memulai seleksi baru. Pilih jam yang berurutan untuk menambah durasi.'),
              duration: Duration(seconds: 1),
            )
          );
        }
      }
    });
  }

  // Helper: "10:30" -> 630 menit
  int _timeToMinutes(String time) {
    var parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  void _goToBookingPage() {
    if (_selectedDateMap != null && _selectedTimeSlots.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookingPage(
            user: widget.user,
            doctor: widget.doctor,
            preSelectedDate: _selectedDateMap!['fullDate'], 
            // UBAH 3: Kirim LIST slots, bukan string tunggal
            preSelectedTimes: _selectedTimeSlots, 
            preSelectedSchedule: _selectedDateMap!['schedule'],
            schedules: [], 
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap pilih Tanggal dan minimal satu Jam.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: size.height * 0.35, 
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [kLightBlueGradient, Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 1.0], 
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: kTextDark),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  const Text('Booking', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kTextDark)),
                  const Spacer(),
                  const SizedBox(width: 48), 
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: size.height * 0.75, 
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDoctorInfo(),
                    const SizedBox(height: 24),
                    _buildStatsRow(),
                    const SizedBox(height: 30),
                    const Text("Schedules", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kTextDark)),
                    const SizedBox(height: 16),
                    _buildDateSelector(),
                    const SizedBox(height: 24),
                    // UBAH 4: Tampilkan info berapa slot dipilih
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Choose Time", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kTextDark)),
                         if (_selectedTimeSlots.isNotEmpty)
                          Text("${_selectedTimeSlots.length} Sesi (${_selectedTimeSlots.length * 30} mnt)", 
                            style: const TextStyle(color: kTealColor, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTimeSelector(),
                    const SizedBox(height: 100), 
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: size.height * 0.12, 
            left: 0, right: 0,
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: NetworkImage(widget.doctor.foto),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey[100]!)),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (_selectedDateMap != null && _selectedTimeSlots.isNotEmpty) 
                      ? _goToBookingPage 
                      : null, 
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kOrange,
                    disabledBackgroundColor: Colors.grey[300],
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 5,
                    shadowColor: kOrange.withOpacity(0.4),
                  ),
                  // UBAH 5: Text tombol dinamis
                  child: Text(
                    _selectedTimeSlots.isEmpty 
                      ? "Pilih Jam" 
                      : "Book (${_selectedTimeSlots.length} Sesi)", 
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDoctorInfo() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 40), 
          Text(
            "Drh. ${widget.doctor.namaDokter}", 
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kTextDark)
          ),
          const SizedBox(height: 4),
          Text(
            widget.doctor.spesialisasi, 
            style: const TextStyle(fontSize: 14, color: kTextLight)
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    final feeString = currencyFormatter.format(widget.doctor.sessionFee).replaceAll('Rp', '').replaceAll(',00', '').trim();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF81D4FA).withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem("${widget.doctor.yearsExperience} Yrs", "Experience"),
          Container(height: 30, width: 1, color: Colors.grey[300]),
          _buildStatItem("Rp $feeString", "Fee / Session"),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kTealDark)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: kTextLight)),
      ],
    );
  }

  Widget _buildDateSelector() {
    if (_availableDates.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20.0),
        child: Center(child: Text("Tidak ada jadwal tersedia 2 minggu ke depan.", style: TextStyle(color: kTextLight))),
      );
    }
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _availableDates.length,
        itemBuilder: (context, index) {
          final dateMap = _availableDates[index];
          final isSelected = _selectedDateMap == dateMap;
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDateMap = dateMap;
                _selectedTimeSlots.clear(); // Reset jam jika tanggal ganti
              });
            },
            child: Container(
              width: 60,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isSelected ? kTealColor : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isSelected ? kTealColor : Colors.grey.shade200),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dateMap['dayName'].toString(), 
                    style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : kTextLight),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    dateMap['dateNum'],
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : kTextDark),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeSelector() {
    if (_selectedDateMap == null) {
      return const Center(child: Text("Silakan pilih tanggal terlebih dahulu.", style: TextStyle(color: kTextLight)));
    }

    final List<String> slots = _generateTimeSlots(_selectedDateMap!['schedule']);

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: slots.map((slot) {
        // UBAH 6: Cek apakah slot ada di LIST
        final isSelected = _selectedTimeSlots.contains(slot);
        return GestureDetector(
          onTap: () => _handleTimeSlotTap(slot), // Panggil fungsi logic baru
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? kTealColor : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isSelected ? kTealColor : Colors.grey.shade200),
              boxShadow: isSelected ? [BoxShadow(color: kTealColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
            ),
            child: Text(
              slot,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : kTextDark,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}