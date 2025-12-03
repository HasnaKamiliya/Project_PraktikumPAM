class Pet {
  final int? id;
  final int userId;
  final String namaHewan;
  final String jenis;
  final String? deskripsi; // Opsional

  Pet({
    this.id,
    required this.userId,
    required this.namaHewan,
    required this.jenis,
    this.deskripsi,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'namaHewan': namaHewan,
      'jenis': jenis,
      'deskripsi': deskripsi,
    };
  }

  factory Pet.fromMap(Map<String, dynamic> map) {
    return Pet(
      id: map['id'],
      userId: map['user_id'],
      namaHewan: map['namaHewan'],
      jenis: map['jenis'],
      deskripsi: map['deskripsi'],
    );
  }
}