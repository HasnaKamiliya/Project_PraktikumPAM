class User {
  final int? id;
  final String username;
  final String password;
  final String namaLengkap;

  User({
    this.id,
    required this.username,
    required this.password,
    required this.namaLengkap,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'namaLengkap': namaLengkap,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      password: map['password'],
      namaLengkap: map['namaLengkap'],
    );
  }
}