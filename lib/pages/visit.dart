import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:url_launcher/url_launcher.dart';

const Color kTealDark = Color(0xFF00897B);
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
  String _userAddress = 'Lokasi Anda';
  String _distanceToClinic = '';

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

  Future<void> _getUserLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _loadingMessage = 'Layanan GPS dimatikan.';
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
    setState(() => _loadingMessage = 'Mendapatkan koordinat real-time...');

    Position? position;

    try {
      position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 8),
      );
    } catch (e) {
      debugPrint("Real-time GPS gagal → fallback last known position");
    }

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
    String formattedDistance = '${(distanceMeters / 1000).toStringAsFixed(2)} km';

    
    String addr = 'Lokasi Anda (alamat tidak ditemukan)';
    try {
      List<Placemark> mark =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      if (mark.isNotEmpty) {
        Placemark p = mark.first;
        addr = '${p.street ?? ''}, ${p.subLocality ?? p.locality ?? ''}';
        if (addr.startsWith(', ')) addr = addr.substring(2);
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _userPosition = position;
      _userAddress = addr;
      _distanceToClinic = formattedDistance;
      _isLoading = false;
    });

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

    final Uri uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&origin=${_userPosition!.latitude},${_userPosition!.longitude}'
      '&destination=${_clinicLocation.latitude},${_clinicLocation.longitude}'
      '&travelmode=driving',
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak bisa membuka Google Maps.')),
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
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.person_pin, color: kPrimaryBlue, size: 24),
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
                              color: kPrimaryBlue,
                              fontWeight: FontWeight.w600),
                        )
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),

         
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
                              width: 80,
                              height: 80,
                              point: LatLng(
                                  _userPosition!.latitude,
                                  _userPosition!.longitude),
                              child: const Icon(Icons.person_pin_circle,
                                  color: kPrimaryBlue, size: 40),
                            ),
                          Marker(
                            width: 80,
                            height: 80,
                            point: _clinicLocation,
                            child: const Icon(Icons.pets,
                                color: Colors.red, size: 40),
                          ),
                        ]),
                      ],
                    ),
            ),
          ),

        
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
                backgroundColor: kPrimaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                disabledBackgroundColor: kPrimaryBlue.withOpacity(0.5),
              ),
              onPressed: _userPosition == null ? null : _launchMapsRoute,
            ),
          ),
        ],
      ),
    );
  }
}
