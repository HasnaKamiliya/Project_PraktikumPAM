import 'package:flutter/material.dart';
import 'package:project/models/user_model.dart';

// Import Halaman Pecahan
import 'package:project/pages/home_content.dart';
import 'package:project/pages/booking_list.dart';
import 'package:project/pages/pet.dart';
import 'package:project/pages/profile.dart';

const Color kPrimaryBlue = Color(0xFF4A49FF);

class HomePage extends StatefulWidget {
  final User user;
  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  // Kunci unik untuk memaksa refresh saat tab di-klik ulang
  final GlobalKey<State> _homeKey = GlobalKey();
  final GlobalKey<State> _petKey = GlobalKey();

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Fungsi callback untuk refresh dari halaman anak
  void _refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Daftar Halaman
    final List<Widget> pages = [
      HomeContentPage(key: _homeKey, user: widget.user),      // Index 0: Dashboard
      BookingsListPage(user: widget.user),                   // Index 1: Booking List
      PetPage(key: _petKey, user: widget.user, onRefreshParent: _refresh), // Index 2: Pet List
      ProfilePage(user: widget.user),                        // Index 3: Profile
    ];

    return Scaffold(
      // Body menampilkan halaman sesuai index
      body: pages.elementAt(_selectedIndex),
      
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05), 
              blurRadius: 20, 
              offset: const Offset(0, -5)
            )
          ],
        ),
        child: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined), label: 'Booking'),
            BottomNavigationBarItem(icon: Icon(Icons.pets), label: 'Pet'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: kPrimaryBlue, 
          unselectedItemColor: Colors.grey[400],
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}