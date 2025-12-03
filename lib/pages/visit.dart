// Lokasi: lib/pages/visit.dart
// (Final Fix: Menggunakan Geocoding Balik untuk menampilkan alamat akurat)

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart'; 
import 'package:geolocator/geolocator.dart'; 
import 'package:geocoding/geocoding.dart'; // Wajib ada untuk Geocoding
import 'package:url_launcher/url_launcher.dart'; 

// --- DEFINISI WARNA (dari main.dart) ---
const Color kTealDark = Color(0xFF00897B); // Hijau Gelap
const Color kPrimaryBlue = Color(0xFF4A49FF); 
const Color kTextDark = Color(0xFF1F2029); 

class VisitClinicPage extends StatefulWidget {
  const VisitClinicPage({super.key});

  @override
  State<VisitClinicPage> createState() => _VisitClinicPageState();
}

class _VisitClinicPageState extends State<VisitClinicPage> {
  bool _isLoading = true;
  String _loadingMessage = 'Mencari lokasi user...';
  Position? _userPosition; 
  String _userAddress = 'Lokasi Anda'; // State untuk menampung alamat user
  
  // Lokasi Klinik HaloVet (Asumsi di Sleman)
  final LatLng _clinicLocation = LatLng(-7.7690, 110.4079);
  final String _clinicAddress = 
        'Jl. Raya Kledokan No.7, Caturtunggal, Sleman';
  late MapController _mapController;
  @override
  void initState() {
    super.initState();
    _mapController = MapController(); 
    _getUserLocation();
  }
  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  // --- FUNGSI 1: Minta Izin & Ambil Lokasi GPS + Alamat ---
  Future<void> _getUserLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      setState(() { _loadingMessage = 'Layanan lokasi (GPS) Anda mati.'; _isLoading = false; }); return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        setState(() { _loadingMessage = 'Izin lokasi ditolak.'; _isLoading = false; }); return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      setState(() { _loadingMessage = 'Izin lokasi ditolak permanen.'; _isLoading = false; }); return;
    }

    if (!mounted) return;
    setState(() { _loadingMessage = 'Mendapatkan koordinat Anda...'; });

    try {
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      
      // Reverse Geocoding untuk mendapatkan alamat user
      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      String userAddr = 'Lokasi Anda';
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        // Ambil nama jalan (street) dan nama area (subLocality/locality)
        userAddr = '${place.street ?? ''}, ${place.subLocality ?? place.locality ?? ''}';
        // Hapus koma di depan jika street null
        if (userAddr.startsWith(', ')) userAddr = userAddr.substring(2);
      }

      if (!mounted) return;
      setState(() {
        _userPosition = position; 
        _userAddress = userAddr;
        _isLoading = false; 
      });

      // Logika Map Controller: fokus ke area user dan klinik
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints([
            LatLng(position.latitude, position.longitude),
            _clinicLocation,
          ]),
          padding: const EdgeInsets.all(50.0),
        ),
      );

    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingMessage = 'Gagal mendapatkan lokasi: $e';
        _isLoading = false;
      });
    }
  }

   // --- FUNGSI 2: Redirect ke Google Maps (Tombol Kunjungi) ---
  Future<void> _launchMapsRoute() async {
      if (_userPosition == null) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lokasi Anda masih belum ditemukan.')),
        );
        return;
      }
      
      // Link maps menggunakan koordinat
      final String googleMapsUrl = 
            'https://www.google.com/maps/dir/' 
            '${_userPosition!.latitude},${_userPosition!.longitude}/' 
            '${_clinicLocation.latitude},${_clinicLocation.longitude}'; 

      final Uri uri = Uri.parse(googleMapsUrl);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tidak bisa membuka Google Maps. Cek konfigurasi izin platform.')),
        );
      }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lokasi Klinik'),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: kTextDark,
        ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Info User Location
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                const Icon(Icons.person_pin, color: kPrimaryBlue, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Lokasi Anda:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(_userAddress, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),

              // 2. Info Alamat Klinik
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Klinik HaloVet (Pusat)', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: kTextDark)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: kTealDark, size: 16),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_clinicAddress)),
                      ],
                    ),
                  ],
                ),
              ),
              
              // 3. Peta In-App (FLUTTER MAP)
              Expanded(
                child: Container(
                  color: Colors.grey[200],
                  child: _isLoading 
                    ? Center(child: Text(_loadingMessage))
                    : FlutterMap( 
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _clinicLocation,
                        initialZoom: 14.0,
                        interactionOptions: const InteractionOptions(
                          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                        ),
                      ),
                      children: [
                        TileLayer( 
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.project',
                        ),
                        MarkerLayer( 
                          markers: [
                            // Pin User (Hanya tampil jika ada posisi)
                            if (_userPosition != null)
                              Marker(
                                width: 80.0,
                                height: 80.0,
                                point: LatLng(_userPosition!.latitude, _userPosition!.longitude),
                                child: const Icon(Icons.person_pin_circle, color: kPrimaryBlue, size: 40),
                              ),
                              // Pin Klinik
                              Marker(
                                width: 80.0,
                                height: 80.0,
                                point: _clinicLocation,
                                child: const Icon(Icons.pets, color: Colors.red, size: 40),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ),

               // 4. Tombol Kunjungi
              Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.directions),
                    label: Text(
                        _isLoading ? _loadingMessage : 'Tunjukkan Rute ke Klinik',
                    ),
                    style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryBlue,
                foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: _userPosition == null ? null : _launchMapsRoute,
                ),
              ),
          ],
        ),
    );
  }
}
