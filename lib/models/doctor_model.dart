class Doctor {
  final int? id;
  final String namaDokter;
  final String spesialisasi;
  final String foto; 
  final int yearsExperience; 
  final double sessionFee; 

  static const List<String> categories = [
    'Anjing & Kucing',
    'Hewan Eksotik',
    'Unggas',
    'Hewan Air',
  ];

  Doctor({
    this.id,
    required this.namaDokter,
    required this.spesialisasi,
    required this.foto,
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
      yearsExperience: map['yearsExperience'] as int,
      sessionFee: (map['sessionFee'] as num).toDouble(),
    );
  }
}