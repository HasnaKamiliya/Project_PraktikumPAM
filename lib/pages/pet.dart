// Lokasi: lib/pages/pet.dart

import 'package:flutter/material.dart';
import 'package:project/helpers/database.dart';
import 'package:project/models/pet_model.dart';
import 'package:project/models/user_model.dart';
import 'package:project/pages/add_pet.dart';

// --- TEMA WARNA ---
const Color kTealDark = Color(0xFF00897B);
const Color kOrange = Color(0xFFFF9800);
const Color kBlueMedium = Color(0xFF2196F3);
const Color kTextDark = Color(0xFF333333);
const Color kTextLight = Color(0xFF9E9E9E);
const Color kBackground = Color(0xFFF5F7FA);

class PetPage extends StatefulWidget {
  final User user;
  final VoidCallback onRefreshParent;

  const PetPage({super.key, required this.user, required this.onRefreshParent});

  @override
  State<PetPage> createState() => _PetPageState();
}

class _PetPageState extends State<PetPage> {
  late Future<List<Pet>> _petsFuture;

  @override
  void initState() {
    super.initState();
    _loadPets();
  }

  void _loadPets() {
    setState(() {
      _petsFuture = DatabaseHelper.instance.getPetsForUser(widget.user.id!);
    });
  }

  void _goToAddPet() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (c) => AddPetPage(user: widget.user)),
    ).then((_) {
      _loadPets();
      widget.onRefreshParent(); // Refresh Home juga jika perlu (misal counter pet)
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text(
          'Hewan Peliharaan Saya',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
        ),
        backgroundColor: Color(0xFF81D4FA),
        elevation: 0,
        automaticallyImplyLeading: false, // Hilangkan tombol back default
      ),
      body: FutureBuilder<List<Pet>>(
        future: _petsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: kTealDark));
          }
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState();
          }

          final pets = snapshot.data!;

          return ListView.builder(
            // Padding bawah besar agar tidak tertutup FAB & Nav Bar
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
            itemCount: pets.length,
            itemBuilder: (context, index) {
              final pet = pets[index];
              return _buildPetCard(pet);
            },
          );
        },
      ),
      
      // --- FAB DI KANAN BAWAH ---
      // Dikasih padding bottom 90 biar naik ke atas Nav Bar
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90.0),
        child: FloatingActionButton(
          onPressed: _goToAddPet,
          backgroundColor: kOrange, // Warna Oranye (Senada Login/Register)
          child: const Icon(Icons.add, color: Colors.white, size: 28),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)]
            ),
            child: Icon(Icons.pets, size: 60, color: Colors.grey.shade300),
          ),
          const SizedBox(height: 16),
          Text(
            "Belum ada hewan peliharaan.",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildPetCard(Pet pet) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // 1. Icon Hewan (Lingkaran Oranye Muda)
          Container(
            width: 60, 
            height: 60,
            decoration: BoxDecoration(
              color: kOrange.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.pets_rounded, color: kOrange, size: 30),
          ),
          
          const SizedBox(width: 16),
          
          // 2. Info Hewan
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nama Hewan
                Text(
                  pet.namaHewan,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: kTextDark,
                  ),
                ),
                const SizedBox(height: 4),
                
                // Deskripsi (Warna Abu)
                if (pet.deskripsi != null && pet.deskripsi!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4.0),
                    child: Text(
                      pet.deskripsi!,
                      style: const TextStyle(fontSize: 13, color: kTextLight),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                // Jenis Hewan (Warna Biru - Klikable look)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: kBlueMedium.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6)
                  ),
                  child: Text(
                    pet.jenis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: kBlueMedium,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}