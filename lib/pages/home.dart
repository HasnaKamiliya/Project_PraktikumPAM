// Lokasi: lib/pages/home.dart

import 'package:flutter/material.dart';
import 'package:project/models/user_model.dart';

// Import Halaman Pecahan
import 'package:project/pages/home_content.dart';
import 'package:project/pages/booking_list.dart';
import 'package:project/pages/pet.dart';
import 'package:project/pages/profile.dart';

const Color kTealDark = Color(0xFF00897B);
const Color kOrange = Color(0xFFFF9800);

class HomePage extends StatefulWidget {
  final User user;
  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final GlobalKey<State> _homeKey = GlobalKey();
  final GlobalKey<State> _petKey = GlobalKey();

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeContentPage(key: _homeKey, user: widget.user),     
      BookingsListPage(user: widget.user),                   
      PetPage(key: _petKey, user: widget.user, onRefreshParent: _refresh), 
      ProfilePage(user: widget.user),                        
    ];

    return Scaffold(
      extendBody: true, // Biar content bisa memanjang ke belakang bottom nav (opsional)
      body: pages.elementAt(_selectedIndex),
      
      // --- UPDATE UI NAVIGATION BAR ---
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08), 
              blurRadius: 20, 
              spreadRadius: 2,
              offset: const Offset(0, -5)
            )
          ],
        ),
        // ClipRRect untuk memotong sudut navbar agar rounded
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          child: BottomNavigationBar(
            items: const <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded), 
                activeIcon: Icon(Icons.home_rounded),
                label: 'Home'
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_month_outlined), 
                activeIcon: Icon(Icons.calendar_month),
                label: 'Booking'
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.pets_outlined), 
                activeIcon: Icon(Icons.pets),
                label: 'Pet'
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded), 
                activeIcon: Icon(Icons.person_rounded),
                label: 'Profile'
              ),
            ],
            currentIndex: _selectedIndex,
            selectedItemColor: kOrange, 
            unselectedItemColor: Colors.grey[400],
            showSelectedLabels: true,
            showUnselectedLabels: true,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            elevation: 0, // Kita pakai shadow dari Container
            selectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            unselectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            onTap: _onItemTapped,
          ),
        ),
      ),
    );
  }
}