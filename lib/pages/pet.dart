import 'package:flutter/material.dart';
import 'package:project/helpers/database.dart';
import 'package:project/models/pet_model.dart';
import 'package:project/models/user_model.dart';
import 'package:project/pages/add_pet.dart';

const Color kPrimaryBlue = Color(0xFF4A49FF);
const Color kBackground = Color(0xFFF9F9F9);
const Color kTextDark = Color(0xFF1F2029);
const Color kTextLight = Color(0xFF7B7F9E);
const Color kOrange = Color(0xFFFF9800);
const Color kTealDark = Color(0xFF00897B);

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text(
          'Hewan Peliharaan Saya',
          style: TextStyle(color: kTextDark, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder<List<Pet>>(
        future: _petsFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.pets, size: 60, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    "Belum ada hewan peliharaan.",
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (c) => AddPetPage(user: widget.user),
                      ),
                    ).then((_) => _loadPets()),
                    child: const Text("Tambah Sekarang"),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final pet = snapshot.data![index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: kOrange.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.pets, color: kOrange),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pet.namaHewan,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: kTextDark,
                          ),
                        ),
                        if (pet.deskripsi != null)
                          Text(
                            pet.deskripsi!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: kTextLight,
                            ),
                          ),
                        Text(
                          pet.jenis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: kPrimaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => AddPetPage(user: widget.user)),
          ).then((_) {
            _loadPets();
            widget.onRefreshParent(); // Refresh Home juga jika perlu
          });
        },
        backgroundColor: kTealDark,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Hewan'),
      ),
    );
  }
}
