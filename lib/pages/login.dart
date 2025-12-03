// Lokasi: lib/pages/login.dart
// (FINAL: Gabungan Landing Page & Login. Tanpa tombol Back)

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:project/pages/regist.dart'; // Target Registrasi
import 'package:project/pages/home.dart'; // Target Home setelah Login
import 'package:project/helpers/database.dart'; 
import 'package:project/models/user_model.dart'; 

// --- DEFINISI WARNA (dari main.dart) ---
const Color kTealDark = Color(0xFF00897B); // Hijau Gelap ("Halo")
const Color kBlueMedium = Color(0xFF2196F3); // Biru Sedang ("Vet")
const Color kOrange = Color(0xFFFF9800); // Oranye (Kucing)
const Color kTextDark = Color(0xFF333333); 
const Color kLightBlueGradient = Color(0xFF81D4FA); // Biru Muda Gradient

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async { 
    if (_formKey.currentState!.validate()) {
      setState(() { _isLoading = true; });
      String username = _usernameController.text;
      String password = _passwordController.text;
      
      try {
        // Logika login ke DatabaseHelper
        final user = await DatabaseHelper.instance.loginUser(username, password);
        
        if (user != null) {
          if (!mounted) return;
          // Navigasi ke HomePage (MainScaffold) setelah login berhasil
          Navigator.pushReplacement(
            context,
            // Kita asumsikan HomePage adalah MainScaffold yang menerima User
            MaterialPageRoute(builder: (context) => HomePage(user: user)), 
          );
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login failed. Incorrect username or password.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        // Cetak error di console untuk debugging
        debugPrint('Login Error: $e'); 
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('An error occurred while trying to log in.'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (mounted) {
          setState(() { _isLoading = false; });
        }
      }
    }
  }

  void _goToRegisterPage() {
    // Navigasi ke halaman Register
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }

  // --- WIDGET HELPER: LOGO HALOVET CUSTOM ---
  Widget _haloVetLogo() {
    return Column(
      children: [
        Image.asset(
          'assets/images/halovet_logo.png',
          height: 250, 
          width: 250, 
          fit: BoxFit.contain,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      // Hapus AppBar, gunakan SystemOverlayStyle untuk kontrol status bar
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent, // Warna status bar transparan
          statusBarIconBrightness: Brightness.dark, // Ikon status bar gelap
          statusBarBrightness: Brightness.light, 
        ),
        child: Stack(
          children: [
            // 1. Background Gradient (Bagian Atas Biru)
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [kLightBlueGradient, Colors.white],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  // Gradient dimulai sedikit lebih tinggi
                  stops: [0.0, 0.55], 
                ),
              ),
            ),

            // 2. Logo HaloVet (Di Atas, Bagian Biru)
            Positioned(
              top: size.height * 0.10, 
              left: 0,
              right: 0,
              child: Center(
                child: _haloVetLogo(),
              ),
            ),

            // 3. Kartu Form Login (Bagian Putih yang Dipendekkan)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: size.height * 0.60, 
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(40.0), // Rounded top
                  ),
                ),
                child: SingleChildScrollView( 
                  padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 40.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          "Welcome!",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: kTextDark
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Log in to your HaloVet account",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 30),

                        // --- Field Username ---
                        TextFormField(
                          controller: _usernameController,
                          decoration: InputDecoration(
                            labelText: 'Username',
                            prefixIcon: const Icon(Icons.person_outline),
                            filled: true,
                            fillColor: Colors.grey[100], 
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none, 
                            ),
                            // FIX: Warna label saat fokus menjadi oranye
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: kTealDark, width: 1), // Garis bawah oranye
                            ),
                            labelStyle: const TextStyle(color: Colors.grey), // Warna default label
                            floatingLabelStyle: const TextStyle(color: kTealDark), // Warna label saat naik
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Username can't be empty";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // --- Field Password ---
                        TextFormField(
                          controller: _passwordController,
                          obscureText: !_isPasswordVisible,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            // FIX: Warna label saat fokus menjadi oranye
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: kTealDark, width: 2), // Garis bawah oranye
                            ),
                            labelStyle: const TextStyle(color: Colors.grey), // Warna default label
                            floatingLabelStyle: const TextStyle(color: kTealDark), // Warna label saat naik
                            suffixIcon: IconButton(
                              icon: Icon(_isPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off),
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                });
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Password can't be empty";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        // --- Tombol Log In (Warna Oranye) ---
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kOrange, // Oranye cerah
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isLoading ? null : _login,
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20, height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                )
                              : const Text(
                                  'Log In',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                        const SizedBox(height: 16),

                        // --- Divider OR ---
                        Row(
                          children: [
                            Expanded(child: Divider(color: Colors.grey[300])),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Text("OR", style: TextStyle(color: Colors.grey[500])),
                            ),
                            Expanded(child: Divider(color: Colors.grey[300])),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // --- Tombol Register (Outlined) ---
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _goToRegisterPage,
                          child: const Text(
                            'Create an Account',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: kTextDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}