// Lokasi: lib/pages/add_booking.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:project/helpers/database.dart';
import 'package:project/models/booking_model.dart';
import 'package:project/models/doctor_model.dart';
import 'package:project/models/pet_model.dart';
import 'package:project/models/schedule_model.dart';
import 'package:project/models/user_model.dart';
import 'package:project/pages/booking_detail.dart'; // [UBAH] Import Booking Detail
import 'package:project/helpers/notification.dart';

// --- DEFINISI WARNA (Tema HaloVet) ---
const Color kTealDark = Color(0xFF00897B);      
const Color kOrange = Color(0xFFFF9800);        
const Color kBlueMedium = Color(0xFF2196F3);    
const Color kTextDark = Color(0xFF333333);
const Color kBackground = Color(0xFFF5F7FA);    

class BookingPage extends StatefulWidget {
  final User user;
  final Doctor doctor;

  final String? preSelectedDate;
  final List<String> preSelectedTimes; 
  final Schedule? preSelectedSchedule;
  final List<Schedule> schedules; 

  const BookingPage({
    super.key,
    required this.user,
    required this.doctor,
    this.preSelectedDate,
    required this.preSelectedTimes, 
    this.preSelectedSchedule,
    required this.schedules, 
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Format Mata Uang
  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  late Future<List<Pet>> _petsFuture;
  Pet? _selectedPet;

  // Data Booking (Hasil Kalkulasi)
  final _dateController = TextEditingController(); // Controller untuk tanggal
  String? _startSlot;
  int _totalDuration = 30;
  double _totalPrice = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Load Hewan
    if (widget.user.id != null) {
      _petsFuture = DatabaseHelper.instance.getPetsForUser(widget.user.id!);
    } else {
      _petsFuture = Future.value([]);
    }

    // Set Tanggal Awal
    if (widget.preSelectedDate != null) {
      _dateController.text = widget.preSelectedDate!;
    }

    _calculateBookingDetails();
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  void _calculateBookingDetails() {
    if (widget.preSelectedTimes.isNotEmpty) {
      List<String> sortedSlots = List.from(widget.preSelectedTimes);
      sortedSlots.sort();
      
      _startSlot = sortedSlots.first;
      _totalDuration = sortedSlots.length * 30;
      _totalPrice = widget.doctor.sessionFee * sortedSlots.length;
    }
  }

  void _saveBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPet == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap pilih hewan peliharaan.'), backgroundColor: kOrange),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Validasi Slot
      for (String slot in widget.preSelectedTimes) {
        bool isAvailable = await DatabaseHelper.instance.isSlotAvailable(
          widget.doctor.id!,
          _dateController.text,
          slot,
        );

        if (!isAvailable) {
          throw Exception("Maaf, slot jam $slot baru saja diambil orang lain.");
        }
      }

      // Simpan Booking
      String bookingCode = 'BKN-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
      
      Booking newBooking = Booking(
        userId: widget.user.id!,
        doctorId: widget.doctor.id!,
        petId: _selectedPet!.id!,
        tanggalBooking: _dateController.text,
        jamBooking: _startSlot!,
        bookingCode: bookingCode,
        durasiTotal: _totalDuration,
        totalHarga: _totalPrice, 
      );
      
      await DatabaseHelper.instance.addBooking(newBooking);

      // Notifikasi Lokal
      NotificationHelper.instance.showNotification(
        id: DateTime.now().millisecondsSinceEpoch % 100000,
        title: 'Booking Berhasil!',
        body: 'Jadwal dengan Drh. ${widget.doctor.namaDokter} terkonfirmasi.',
      );

      if (!mounted) return;
      _showSuccessDialog(bookingCode);
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll("Exception: ", "")), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog(String bookingCode) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_rounded, color: kTealDark, size: 70),
            const SizedBox(height: 16),
            const Text('Booking Berhasil!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Kode: $bookingCode', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 24),
            
            // Tombol Lihat Detail
            TextButton(
              onPressed: () {
                Navigator.pop(ctx); // Tutup Dialog
                
                // [UBAH DI SINI] Arahkan ke BookingDetailPage
                // Kita buat Map data manual agar mirip dengan output database
                final Map<String, dynamic> bookingData = {
                  'bookingCode': bookingCode,
                  'totalBiaya': _totalPrice,
                  'sesiMulai': _startSlot,
                  'namaDokter': widget.doctor.namaDokter,
                  'spesialisasi': widget.doctor.spesialisasi,
                  'namaHewan': _selectedPet!.namaHewan,
                  'tanggalBooking': _dateController.text,
                  'durasiTotal': _totalDuration,
                };

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BookingDetailPage(bookingData: bookingData),
                  ),
                );
              },
              child: const Text('Lihat Detail Booking', style: TextStyle(color: kTealDark, fontWeight: FontWeight.bold)),
            ),

            const SizedBox(height: 8),

            // Tombol Selesai
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx); // Tutup Dialog
                  Navigator.pop(context); // Tutup Halaman Konfirmasi
                  Navigator.pop(context); // Kembali ke Home/List
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Selesai'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text('Konfirmasi Booking', style: TextStyle(color: kTextDark, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: kTextDark),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0), 
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- 1. KARTU RINGKASAN DOKTER ---
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Foto Dokter
                    Container(
                      width: 70, 
                      height: 70,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        color: Colors.blue[50],
                        image: DecorationImage(
                          image: AssetImage(widget.doctor.foto),
                          fit: BoxFit.cover,
                          onError: (_,__) {}
                        )
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Info Teks
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.doctor.namaDokter,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kTextDark),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: kTealDark.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6)
                            ),
                            child: Text(
                              widget.doctor.spesialisasi,
                              style: const TextStyle(fontSize: 12, color: kTealDark, fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                "${widget.doctor.yearsExperience} Thn Pengalaman", 
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // --- 2. DETAIL WAKTU & HARGA ---
              const Text("Detail Jadwal", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kTextDark)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(Icons.calendar_today, "Tanggal", _dateController.text),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1)),
                    _buildDetailRow(Icons.access_time, "Waktu", "$_startSlot WIB ($_totalDuration Menit)"),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.monetization_on_outlined, color: kOrange, size: 20),
                            SizedBox(width: 12),
                            Text("Total Biaya", style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                        Text(
                          currencyFormatter.format(_totalPrice),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kOrange),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // --- 3. PILIH HEWAN (Dropdown) ---
              const Text(
                "Pasien (Hewan)", 
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kTextDark)
              ),
              const SizedBox(height: 12),
              
              FutureBuilder<List<Pet>>(
                future: _petsFuture,
                builder: (context, snapshot) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<Pet>(
                        value: _selectedPet,
                        hint: const Text("Pilih hewan yang akan diperiksa...", style: TextStyle(color: Colors.grey, fontSize: 14)),
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: kTealDark),
                        items: (snapshot.data ?? []).map((pet) {
                          return DropdownMenuItem<Pet>(
                            value: pet,
                            child: Row(
                              children: [
                                const Icon(Icons.pets, size: 16, color: kTealDark),
                                const SizedBox(width: 8),
                                Text(
                                  "${pet.namaHewan} (${pet.jenis})",
                                  style: const TextStyle(color: kTextDark, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedPet = val),
                      ),
                    ),
                  );
                },
              ),
              
              // Pesan Error jika hewan kosong
              FutureBuilder<List<Pet>>(
                future: _petsFuture,
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data!.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Row(
                        children: const [
                          Icon(Icons.info_outline, color: Colors.red, size: 14),
                          SizedBox(width: 6),
                          Text(
                            "Belum ada data hewan. Tambah di menu Profil.",
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

              const Spacer(),

              // --- 4. TOMBOL KONFIRMASI (Oranye) ---
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveBooking,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kOrange, // Menggunakan warna Oranye
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shadowColor: kOrange.withOpacity(0.4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isLoading 
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                    : const Text(
                        "Konfirmasi Booking",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                ),
              ),
              const SizedBox(height: 10), 
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: kTealDark, size: 20),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(color: Colors.grey)),
          ],
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, color: kTextDark)),
      ],
    );
  }
}