class Booking {
  final int? id;
  final int userId;
  final int doctorId;
  final int petId;
  final String tanggalBooking;
  final String jamBooking;
  final String bookingCode;

  Booking({
    this.id,
    required this.userId,
    required this.doctorId,
    required this.petId,
    required this.tanggalBooking,
    required this.jamBooking,
    required this.bookingCode,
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
    );
  }
}