class Booking {
  final int? id;
  final int userId;
  final int doctorId;
  final int petId;
  final String tanggalBooking;
  final String jamBooking;
  final String bookingCode;
  
  final int durasiTotal;
  final double totalHarga;

  Booking({
    this.id,
    required this.userId,
    required this.doctorId,
    required this.petId,
    required this.tanggalBooking,
    required this.jamBooking,
    required this.bookingCode,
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
      durasiTotal: map['durasiTotal'] ?? 30, 
      totalHarga: (map['totalHarga'] ?? 0).toDouble(), 
    );
  }
}