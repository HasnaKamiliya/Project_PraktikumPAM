import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart'; 
import 'dart:convert'; 

// IMPORT MODEL DARI FOLDER MODELS (JANGAN DEFINISIKAN ULANG DI SINI)
import 'package:project/models/user_model.dart';
import 'package:project/models/pet_model.dart';
import 'package:project/models/doctor_model.dart';
import 'package:project/models/schedule_model.dart';
import 'package:project/models/booking_model.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'klinik_hewan_v3.db'); // Versi V3 biar bersih
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('PRAGMA foreign_keys = ON');

    // Tabel Users (Tanpa NIM sesuai request)
    await db.execute('''
      CREATE TABLE Users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        namaLengkap TEXT NOT NULL
      )
    ''');

    // Tabel Pets (Ada deskripsi)
    await db.execute('''
      CREATE TABLE Pets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        namaHewan TEXT NOT NULL,
        jenis TEXT,
        deskripsi TEXT, 
        FOREIGN KEY (user_id) REFERENCES Users (id) ON DELETE CASCADE
      )
    ''');

    // Tabel Doctors (Sederhana)
    await db.execute('''
      CREATE TABLE Doctors (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        namaDokter TEXT NOT NULL,
        spesialisasi TEXT,
        foto TEXT,
        yearsExperience INTEGER,
        sessionFee REAL
      )
    ''');

    // Tabel Schedules
    await db.execute('''
      CREATE TABLE Schedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        doctor_id INTEGER NOT NULL,
        hari TEXT NOT NULL,
        jamMulai TEXT NOT NULL,
        jamSelesai TEXT NOT NULL,
        FOREIGN KEY (doctor_id) REFERENCES Doctors (id) ON DELETE CASCADE
      )
    ''');

    // Tabel Bookings
    await db.execute('''
      CREATE TABLE Bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        doctor_id INTEGER NOT NULL,
        pet_id INTEGER NOT NULL,
        tanggalBooking TEXT NOT NULL,
        jamBooking TEXT NOT NULL,
        bookingCode TEXT NOT NULL, 
        FOREIGN KEY (user_id) REFERENCES Users (id) ON DELETE CASCADE,
        FOREIGN KEY (doctor_id) REFERENCES Doctors (id) ON DELETE CASCADE,
        FOREIGN KEY (pet_id) REFERENCES Pets (id) ON DELETE CASCADE
      )
    ''');

    // --- Seeding Data ---
    await db.rawInsert('''
      INSERT INTO Doctors (id, namaDokter, spesialisasi, foto, yearsExperience, sessionFee) 
      VALUES (1, 'Rina Wijaya', 'Ahli Gizi Hewan', 'assets/images/dokter1.png', 10, 70000.0)
    ''');
    await db.rawInsert('''
      INSERT INTO Doctors (id, namaDokter, spesialisasi, foto, yearsExperience, sessionFee) 
      VALUES (2, 'Taufiq H.', 'Spesialis Bedah & Ortopedi', 'assets/images/dokter2.png', 5, 55000.0)
    ''');
    
    await db.rawInsert("INSERT INTO Schedules (doctor_id, hari, jamMulai, jamSelesai) VALUES (1, 'Senin', '09:00', '17:00')");
    await db.rawInsert("INSERT INTO Schedules (doctor_id, hari, jamMulai, jamSelesai) VALUES (1, 'Selasa', '09:00', '17:00')");
    await db.rawInsert("INSERT INTO Schedules (doctor_id, hari, jamMulai, jamSelesai) VALUES (2, 'Kamis', '10:00', '15:00')");
  }

  // --- CRUD ---
  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var hash = sha256.convert(bytes);
    return hash.toString();
  }

  Future<void> registerUser(User user) async {
    final db = await instance.database;
    String hashedPassword = _hashPassword(user.password);
    Map<String, dynamic> userMap = {
      'username': user.username, 'password': hashedPassword, 
      'namaLengkap': user.namaLengkap
    };
    await db.insert('Users', userMap, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<User?> loginUser(String username, String password) async {
    final db = await instance.database;
    String hashedPassword = _hashPassword(password);
    var res = await db.query('Users', where: 'username = ? AND password = ?', whereArgs: [username, hashedPassword]);
    return res.isNotEmpty ? User.fromMap(res.first) : null;
  }

  Future<void> addPet(Pet pet) async {
    final db = await instance.database;
    await db.insert('Pets', pet.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Pet>> getPetsForUser(int userId) async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query('Pets', where: 'user_id = ?', whereArgs: [userId]);
    return List.generate(maps.length, (i) => Pet.fromMap(maps[i]));
  }
  
  Future<List<Doctor>> getAllDoctors() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query('Doctors');
    return List.generate(maps.length, (i) => Doctor.fromMap(maps[i]));
  }

  Future<List<Schedule>> getSchedulesForDoctor(int doctorId) async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query('Schedules', where: 'doctor_id = ?', whereArgs: [doctorId]);
    return List.generate(maps.length, (i) => Schedule.fromMap(maps[i]));
  }

  Future<void> addBooking(Booking booking) async {
    final db = await instance.database;
    await db.insert('Bookings', booking.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getGroupedBookingsForUser(int userId) async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT B.bookingCode, B.tanggalBooking, MIN(B.jamBooking) as sesiMulai, 
        COUNT(B.id) * 30 as durasiTotal, (COUNT(B.id) * 100000) as totalBiaya,
        D.namaDokter, P.namaHewan
      FROM Bookings B
      JOIN Doctors D ON B.doctor_id = D.id
      JOIN Pets P ON B.pet_id = P.id
      WHERE B.user_id = ?
      GROUP BY B.bookingCode
      ORDER BY B.tanggalBooking DESC, sesiMulai DESC
    ''', [userId]);
  }

  Future<bool> isSlotAvailable(int doctorId, String tanggal, String jam) async {
    final db = await instance.database;
    final List<Map<String, dynamic>> result = await db.query(
      'Bookings', where: 'doctor_id = ? AND tanggalBooking = ? AND jamBooking = ?',
      whereArgs: [doctorId, tanggal, jam],
    );
    return result.isEmpty; 
  }
}