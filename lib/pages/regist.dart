// Lokasi: lib/pages/regist.dart
// (Perbaikan BUG Tombol Back -> LandingPage)

import 'package:flutter/services.dart'; 
import 'package:project/helpers/database.dart';
import 'package:project/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:project/pages/login.dart';
import 'package:project/pages/landing_page.dart'; // <-- 1. IMPORT TAMBAHAN

// Class StatefulWidget (Tidak Berubah)
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

// Class State (LOGIKA TIDAK BERUBAH)
class _RegisterPageState extends State<RegisterPage> {
  // ... (Semua controller & fungsi _register, dispose, dll) ...
  // ... (BIARKAN SAMA, SUDAH BENAR) ...
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _namaController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _register() async {
    if (_formKey.currentState!.validate()) {
      String nama = _namaController.text;
      String username = _usernameController.text;
      String password = _passwordController.text;
      try {
        User newUser = User(
          username: username,
          password: password,
          namaLengkap: nama,
        );
        await DatabaseHelper.instance.registerUser(newUser);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration Successful! Please log in.'),
            backgroundColor: kTealDark,
          ),
        );
        Navigator.pop(context); 
      } catch (e) {
        print(e);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration Failed. Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _haloVetLogo() {
    return Column(
      children: [
        // Gambar Logo HaloVet (lebih besar)
        Image.asset(
          'assets/images/halovet_logo.png',
          height: 250, // Diperkecil sedikit agar tidak terlalu memakan tempat saat dinaikkan
          width: 250, 
          fit: BoxFit.contain,
        ),
      ],
    );
  }

  // --- 3. FUNGSI 'build()' ---
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      ),
      extendBodyBehindAppBar: true,

      body: Stack(
        children: [
          // 1. Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF81D4FA), Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.6],
              ),
            ),
          ),

          // Positioned(
          //     top: size.height * 0.03, 
          //     left: 0,
          //     right: 0,
          //     child: Center(
          //       child: _haloVetLogo(),
          //     ),
          //   ),

          // 2. Form Register (ListView)
          ListView(
            children: [
              SizedBox(height: size.height * 0.20), 
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(40.0),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ... (Judul, Field Nama, Username, Pass, Konfirm Pass) ...
                        // ... (SEMUA TextFormField BIARKAN SAMA) ...
                        
                        const Text(
                          "Create Account",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Regist to get started",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 30),

                        TextFormField(
                          controller: _namaController,
                          decoration: InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: const Icon(Icons.badge_outlined),
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: kTealDark, width: 1), // Garis bawah oranye
                            ),
                            labelStyle: const TextStyle(color: Colors.grey), // Warna default label
                            floatingLabelStyle: const TextStyle(color: kTealDark),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Full Name can't be empty";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        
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
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: kTealDark, width: 1), // Garis bawah oranye
                            ),
                            labelStyle: const TextStyle(color: Colors.grey), // Warna default label
                            floatingLabelStyle: const TextStyle(color: kTealDark),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Username can't be empty";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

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
                            
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: kTealDark, width: 1), // Garis bawah oranye
                            ),
                            labelStyle: const TextStyle(color: Colors.grey), // Warna default label
                            floatingLabelStyle: const TextStyle(color: kTealDark),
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
                            if (value.length < 6) {
                              return 'Password should be at least 6 characters long';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: !_isConfirmPasswordVisible,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: kTealDark, width: 1), // Garis bawah oranye
                            ),
                            labelStyle: const TextStyle(color: Colors.grey), // Warna default label
                            floatingLabelStyle: const TextStyle(color: kTealDark),
                            suffixIcon: IconButton(
                              icon: Icon(_isConfirmPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off),
                              onPressed: () {
                                setState(() {
                                  _isConfirmPasswordVisible =
                                      !_isConfirmPasswordVisible;
                                });
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Password can't be empty";
                            }
                            if (value != _passwordController.text) {
                              return "Password doesn't match";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF9800), // Oranye
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _register,
                          child: const Text(
                            'Register',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Already have an account?"),
                            TextButton(
                              onPressed: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (context) => const LoginPage()),
                                );
                              },
                              child: const Text(
                                'Login here',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFFF9800), // Oranye
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // --- 3. ⬇️⬇️ INI DIA PERBAIKANNYA ⬇️⬇️ ---
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.1),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                  // GANTI FUNGSI INI:
                  onPressed: () {
                    // HAPUS: Navigator.pop(context);
                    
                    // GANTI JADI INI: (Nuke & Pulang ke LandingPage)
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginPage()),
                      (Route<dynamic> route) => false, // Hapus semua
                    );
                  },
                ),
              ),
            ),
          ),
          // --- ⬆️⬆️ AKHIR PERBAIKAN ⬆️⬆️ ---
        ],
      ),
    );
  }
}