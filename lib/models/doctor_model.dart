// Lokasi: lib/models/doctor_model.dart

class Doctor {
  final int? id;
  final String namaDokter;
  final String spesialisasi;
  final String foto; // Kita simpan path/url fotonya
  
  // --- ATRIBUT BARU ---
  final int yearsExperience; 
  final double sessionFee; 

  Doctor({
    this.id,
    required this.namaDokter,
    required this.spesialisasi,
    required this.foto,
    // Atribut wajib yang baru
    required this.yearsExperience,
    required this.sessionFee,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'namaDokter': namaDokter,
      'spesialisasi': spesialisasi,
      'foto': foto,
      'yearsExperience': yearsExperience,
      'sessionFee': sessionFee,
    };
  }

  factory Doctor.fromMap(Map<String, dynamic> map) {
    return Doctor(
      id: map['id'],
      namaDokter: map['namaDokter'],
      spesialisasi: map['spesialisasi'],
      foto: map['foto'],
      // Pastikan konversi tipe data
      yearsExperience: map['yearsExperience'] as int,
      sessionFee: (map['sessionFee'] as num).toDouble(),
    );
  }
}