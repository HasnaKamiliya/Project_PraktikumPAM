class Schedule {
  final int? id;
  final int doctorId;
  final String hari;
  final String jamMulai;
  final String jamSelesai;

  Schedule({
    this.id,
    required this.doctorId,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'doctor_id': doctorId,
      'hari': hari,
      'jamMulai': jamMulai,
      'jamSelesai': jamSelesai,
    };
  }

  factory Schedule.fromMap(Map<String, dynamic> map) {
    return Schedule(
      id: map['id'],
      doctorId: map['doctor_id'],
      hari: map['hari'],
      jamMulai: map['jamMulai'],
      jamSelesai: map['jamSelesai'],
    );
  }
}