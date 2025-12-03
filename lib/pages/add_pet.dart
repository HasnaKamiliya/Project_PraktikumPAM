// Lokasi: lib/pages/add_pet.dart
// (FINAL FIX: Menambahkan Field Deskripsi Opsional)

import 'package:flutter/material.dart';
import 'package:project/helpers/database.dart';
import 'package:project/models/pet_model.dart';
import 'package:project/models/user_model.dart';

// --- DEFINISI WARNA (dari main.dart agar kodingan ini standalone) ---
const Color kTealDark = Color(0xFF00897B); // Hijau Gelap
const Color kOrange = Color(0xFFFF9800); // Oranye
const Color kTextDark = Color(0xFF333333); 

class AddPetPage extends StatefulWidget {
  // FIX: Menerima User lengkap agar konsisten dengan navigasi Profile
  final User user; 

  const AddPetPage({super.key, required this.user});

  @override
  State<AddPetPage> createState() => _AddPetPageState();
}

class _AddPetPageState extends State<AddPetPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _deskripsiController = TextEditingController(); // Controller baru
  
  // Variabel untuk Dropdown Jenis Hewan
  String? _selectedJenis;
  final List<String> _jenisHewanList = ['Kucing', 'Anjing', 'Kelinci', 'Hamster', 'Burung', 'Lainnya'];

  bool _isLoading = false;

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  // Fungsi untuk menyimpan hewan
  void _savePet() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; 
      });

      try {
        // Buat objek Pet baru dengan deskripsi
        Pet newPet = Pet(
          userId: widget.user.id!, // Ambil ID dari objek user
          namaHewan: _namaController.text,
          jenis: _selectedJenis!, // Pasti ada karena validator
          deskripsi: _deskripsiController.text.isNotEmpty ? _deskripsiController.text : null, // Simpan null jika kosong
        );

        // Panggil database helper
        await DatabaseHelper.instance.addPet(newPet);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hewan berhasil ditambahkan!'),
            backgroundColor: kTealDark,
          ),
        );
        Navigator.pop(context); // Kembali ke halaman profil
      } catch (e) {
        debugPrint('Error saving pet: $e');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan. Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false; 
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Tambah Hewan Peliharaan'),
        backgroundColor: Colors.white,
        foregroundColor: kTextDark,
        elevation: 0,
      ),
      body: SingleChildScrollView( // Agar tidak overflow saat keyboard muncul
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              
              // 1. Text Field "Nama Hewan"
              TextFormField(
                controller: _namaController,
                decoration: InputDecoration(
                  labelText: 'Nama Hewan',
                  hintText: 'Contoh: Moly, Ciko',
                  prefixIcon: const Icon(Icons.pets, color: kTealDark),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: kTealDark, width: 2),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama hewan tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // 2. Dropdown "Jenis Hewan" (Lebih baik daripada Textfield manual)
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Jenis Hewan',
                  prefixIcon: const Icon(Icons.category, color: kTealDark),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                value: _selectedJenis,
                items: _jenisHewanList.map((String jenis) {
                  return DropdownMenuItem<String>(
                    value: jenis,
                    child: Text(jenis),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedJenis = newValue;
                  });
                },
                validator: (value) => value == null ? 'Wajib pilih jenis hewan' : null,
              ),
              const SizedBox(height: 20),

              // 3. Text Field "Deskripsi" (BARU & OPSIONAL)
              TextFormField(
                controller: _deskripsiController,
                maxLines: 3, // Multi-line agar bisa nulis panjang
                decoration: InputDecoration(
                  labelText: 'Deskripsi / Catatan (Opsional)',
                  hintText: 'Misal: Warna bulu putih, alergi ikan, dsb.',
                  prefixIcon: const Icon(Icons.description, color: kTealDark),
                  alignLabelWithHint: true, // Label di pojok atas textarea
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: kTealDark, width: 2),
                  ),
                ),
                // Tidak ada validator karena opsional
              ),
              const SizedBox(height: 40),

              // 4. Tombol Simpan
              ElevatedButton(
                onPressed: _isLoading ? null : _savePet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24, height: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                      )
                    : const Text(
                        'Simpan Hewan',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}