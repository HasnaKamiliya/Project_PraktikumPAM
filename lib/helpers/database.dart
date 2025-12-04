import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart'; 
import 'dart:convert'; 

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
    
    String path = join(documentsDirectory.path, 'klinik_hewan_v5.db'); 
    
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('PRAGMA foreign_keys = ON');

    await db.execute('''
      CREATE TABLE Users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        namaLengkap TEXT NOT NULL
      )
    ''');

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

    await db.execute('''
      CREATE TABLE Bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        doctor_id INTEGER NOT NULL,
        pet_id INTEGER NOT NULL,
        tanggalBooking TEXT NOT NULL,
        jamBooking TEXT NOT NULL,
        bookingCode TEXT NOT NULL, 
        durasiTotal INTEGER,
        totalHarga REAL,
        FOREIGN KEY (user_id) REFERENCES Users (id) ON DELETE CASCADE,
        FOREIGN KEY (doctor_id) REFERENCES Doctors (id) ON DELETE CASCADE,
        FOREIGN KEY (pet_id) REFERENCES Pets (id) ON DELETE CASCADE
      )
    ''');
    
    await db.rawInsert('''
      INSERT INTO Doctors (id, namaDokter, spesialisasi, foto, yearsExperience, sessionFee) 
      VALUES (1, 'Drh. Rina Wijaya', 'Anjing & Kucing', 'assets/images/dokter1.png', 8, 75000.0)
    ''');

    await db.rawInsert('''
      INSERT INTO Doctors (id, namaDokter, spesialisasi, foto, yearsExperience, sessionFee) 
      VALUES (2, 'Drh. Taufiq Hidayat', 'Hewan Eksotik', 'assets/images/dokter2.png', 5, 100000.0)
    ''');

    await db.rawInsert('''
      INSERT INTO Doctors (id, namaDokter, spesialisasi, foto, yearsExperience, sessionFee) 
      VALUES (3, 'Drh. Siti Aminah', 'Unggas', 'assets/images/dokter3.png', 12, 65000.0)
    ''');

    await db.rawInsert('''
      INSERT INTO Doctors (id, namaDokter, spesialisasi, foto, yearsExperience, sessionFee) 
      VALUES (4, 'Drh. Budi Santoso', 'Hewan Air', 'assets/images/dokter4.png', 4, 85000.0)
    ''');
    
    // Jadwal Drh Rina (Anjing & Kucing) - Senin & Rabu
    await db.rawInsert("INSERT INTO Schedules (doctor_id, hari, jamMulai, jamSelesai) VALUES (1, 'Senin', '09:00', '15:00')");
    await db.rawInsert("INSERT INTO Schedules (doctor_id, hari, jamMulai, jamSelesai) VALUES (1, 'Rabu', '09:00', '15:00')");

    // Jadwal Drh Taufiq (Eksotik) - Selasa & Kamis
    await db.rawInsert("INSERT INTO Schedules (doctor_id, hari, jamMulai, jamSelesai) VALUES (2, 'Selasa', '13:00', '20:00')");
    await db.rawInsert("INSERT INTO Schedules (doctor_id, hari, jamMulai, jamSelesai) VALUES (2, 'Kamis', '13:00', '20:00')");

    // Jadwal Drh Siti (Unggas) - Jumat
    await db.rawInsert("INSERT INTO Schedules (doctor_id, hari, jamMulai, jamSelesai) VALUES (3, 'Jumat', '08:00', '11:00')");

    // Jadwal Drh Budi (Hewan Air) - Sabtu
    await db.rawInsert("INSERT INTO Schedules (doctor_id, hari, jamMulai, jamSelesai) VALUES (4, 'Sabtu', '10:00', '14:00')");
  }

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
      SELECT 
        B.bookingCode, 
        B.tanggalBooking, 
        B.jamBooking as sesiMulai, 
        B.durasiTotal, 
        B.totalHarga as totalBiaya, 
        D.namaDokter, 
        D.spesialisasi, 
        P.namaHewan
      FROM Bookings B
      JOIN Doctors D ON B.doctor_id = D.id
      JOIN Pets P ON B.pet_id = P.id
      WHERE B.user_id = ?
      ORDER BY B.tanggalBooking DESC, B.jamBooking DESC
    ''', [userId]);
  }

  //cek slot
  Future<bool> isSlotAvailable(int doctorId, String tanggal, String jam) async {
    final db = await instance.database;
    
    //semua booking untuk dokter & tanggal tersebut
    final List<Map<String, dynamic>> bookings = await db.query(
      'Bookings', 
      where: 'doctor_id = ? AND tanggalBooking = ?',
      whereArgs: [doctorId, tanggal],
    );

    int requestedTime = _timeToMinutes(jam);

    for (var b in bookings) {
      int start = _timeToMinutes(b['jamBooking']);
      int duration = b['durasiTotal'] ?? 30; 
      int end = start + duration;

      //cek bentrok
      if (requestedTime >= start && requestedTime < end) {
        return false; //bentrok
      }
    }
    
    return true; //ga bentrok
  }

  int _timeToMinutes(String time) {
    try {
      var parts = time.split(':');
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    } catch (e) {
      return 0;
    }
  }
}