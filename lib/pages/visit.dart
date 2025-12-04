import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:url_launcher/url_launcher.dart';

const Color kTealDark = Color(0xFF00897B);
const Color kTextDark = Color(0xFF1F2029);
const Color kOrange = Color(0xFFFF9800);

class VisitClinicPage extends StatefulWidget {
  const VisitClinicPage({super.key});

  @override
  State<VisitClinicPage> createState() => _VisitClinicPageState();
}

class _VisitClinicPageState extends State<VisitClinicPage> {
  bool _isLoading = true;
  String _loadingMessage = 'Mencari lokasi user...';
  Position? _userPosition;
  String _userAddress = 'Lokasi Anda';
  String _distanceToClinic = '';

  final LatLng _clinicLocation = LatLng(-7.7690, 110.4079);
  final String _clinicAddress = 'Jl. Raya Kledokan No.7, Caturtunggal, Sleman';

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

  Future<void> _getUserLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _loadingMessage = 'Layanan GPS tidak aktif.';
        _isLoading = false;
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _loadingMessage = 'Izin lokasi ditolak.';
          _isLoading = false;
        });
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _loadingMessage = 'Izin lokasi ditolak permanen.';
        _isLoading = false;
      });
      return;
    }

    if (!mounted) return;
    setState(() => _loadingMessage = 'Mendapatkan lokasi...');

    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 8),
      );
    } catch (_) {}

    if (position == null) {
      position = await Geolocator.getLastKnownPosition();
    }

    if (position == null) {
      setState(() {
        _loadingMessage = 'Gagal mendapatkan lokasi.';
        _isLoading = false;
      });
      return;
    }

    double distanceMeters = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      _clinicLocation.latitude,
      _clinicLocation.longitude,
    );

    setState(() {
      _userPosition = position;
      _distanceToClinic = '${(distanceMeters / 1000).toStringAsFixed(2)} km';
      _isLoading = false; // tombol langsung aktif
    });

    // reverse geocoding (tanpa hentikan tombol map)
    try {
      List<Placemark> mark =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      if (mark.isNotEmpty) {
        Placemark p = mark.first;
        setState(() {
          _userAddress =
              '${p.street ?? ''}, ${p.subLocality ?? p.locality ?? ''}'.trim();
        });
      }
    } catch (_) {}

    // buat kamera map mencakup dua titik
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints([
          LatLng(position.latitude, position.longitude),
          _clinicLocation,
        ]),
        padding: const EdgeInsets.all(50),
      ),
    );
  }

  Future<void> _launchMapsRoute() async {
    if (_userPosition == null) return;

    final Uri googleMapsUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&origin=${_userPosition!.latitude},${_userPosition!.longitude}'
      '&destination=${_clinicLocation.latitude},${_clinicLocation.longitude}'
      '&travelmode=driving',
    );

    // langsung buka, tanpa canLaunchUrl (yang sering gagal pada Android 11+)
    try {
      await launchUrl(
        googleMapsUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      await launchUrl(googleMapsUri, mode: LaunchMode.platformDefault);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white, 
        title: const Text('Daftar Artikel', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Color(0xFF81D4FA),
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // lokasi user
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.person_pin, color: kOrange, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Lokasi Anda:',
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(
                        _userAddress,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      if (_distanceToClinic.isNotEmpty)
                        Text(
                          'Jarak ke Klinik: $_distanceToClinic',
                          style: const TextStyle(
                              fontSize: 14,
                              color: kOrange,
                              fontWeight: FontWeight.w600),
                        )
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(),

          // alamat klinik
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on, color: kTealDark, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Klinik HaloVet (Pusat)\n$_clinicAddress',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
          ),

          // map
          Expanded(
            child: Container(
              color: Colors.grey[200],
              child: _isLoading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 10),
                          Text(_loadingMessage),
                        ],
                      ),
                    )
                  : FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _clinicLocation,
                        initialZoom: 14,
                        interactionOptions: const InteractionOptions(
                          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                        ),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.project',
                        ),
                        MarkerLayer(markers: [
                          if (_userPosition != null)
                            Marker(
                              point: LatLng(_userPosition!.latitude,
                                  _userPosition!.longitude),
                              width: 80,
                              height: 80,
                              child: const Icon(Icons.person_pin_circle,
                                  color: kOrange, size: 40),
                            ),
                          Marker(
                            point: _clinicLocation,
                            width: 80,
                            height: 80,
                            child: const Icon(Icons.pets,
                                color: Colors.red, size: 40),
                          ),
                        ])
                      ],
                    ),
            ),
          ),

          // tombol rute
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.directions),
              label: Text(
                _userPosition == null
                    ? 'Menunggu lokasi...'
                    : 'Tunjukkan Rute ke Klinik ($_distanceToClinic)',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: kOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                disabledBackgroundColor: kOrange.withOpacity(0.5),
              ),
              onPressed: _userPosition == null ? null : _launchMapsRoute,
            ),
          ),
        ],
      ),
    );
  }
}