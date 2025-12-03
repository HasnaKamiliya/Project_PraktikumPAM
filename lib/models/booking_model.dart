class Booking {
  final int? id;
  final int userId;
  final int doctorId;
  final int petId;
  final String tanggalBooking;
  final String jamBooking;
  final String bookingCode;
  
  // KOLOM BARU UNTUK MULTI-SLOT
  final int durasiTotal; // Dalam menit (misal: 30, 60, 90)
  final double totalHarga; // Total biaya sesi

  Booking({
    this.id,
    required this.userId,
    required this.doctorId,
    required this.petId,
    required this.tanggalBooking,
    required this.jamBooking,
    required this.bookingCode,
    // Kita buat required agar saat create booking baru data ini wajib ada
    required this.durasiTotal, 
    required this.totalHarga,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'doctor_id': doctorId,
      'pet_id': petId,
      'tanggalBooking': tanggalBooking,
      'jamBooking': jamBooking,
      'bookingCode': bookingCode,
      // Simpan data baru ke DB
      'durasiTotal': durasiTotal,
      'totalHarga': totalHarga,
    };
  }

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'],
      userId: map['user_id'],
      doctorId: map['doctor_id'],
      petId: map['pet_id'],
      tanggalBooking: map['tanggalBooking'],
      jamBooking: map['jamBooking'],
      bookingCode: map['bookingCode'],
      
      // Handle data lama: Jika null (data lama), set default 30 menit & harga 0
      durasiTotal: map['durasiTotal'] ?? 30, 
      // Pastikan dikonversi ke double agar tidak error jika DB menyimpan int
      totalHarga: (map['totalHarga'] ?? 0).toDouble(), 
    );
  }
}