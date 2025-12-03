// Lokasi: lib/pages/health_article.dart
// (FINAL FIX: Mengambil data dari API Vercel + Model Article Lokal yang Lengkap)

import 'package:flutter/material.dart';
import 'package:project/models/user_model.dart';
import 'package:http/http.dart' as http; 
import 'dart:convert'; 
// import 'package:url_launcher/url_launcher.dart'; // Opsional jika mau buka link

// --- DEFINISI WARNA (dari main.dart agar kodingan ini standalone) ---
const Color kTealDark = Color(0xFF00897B); // Hijau Gelap
const Color kTextDark = Color(0xFF333333);
const Color kOrange = Color(0xFFFF9800); 

// --- MODEL ARTIKEL LOKAL (Lengkap dengan description) ---
class Article {
  final String title;
  final String sourceLink; // Link asli artikel
  final String imageUrl;
  final String content;    // Isi artikel (bisa panjang)
  final String category;
  final String description; // Ringkasan singkat untuk list

  Article({
    required this.title, 
    required this.sourceLink, 
    required this.imageUrl, 
    required this.content, 
    required this.category,
    required this.description, 
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    // Logika parsing yang fleksibel
    String contentText = json['content'] ?? 'Ringkasan tidak tersedia.';
    
    return Article(
      title: json['title'] ?? 'Judul Tidak Diketahui',
      sourceLink: json['source_link'] ?? '#',
      imageUrl: json['image_url'] ?? 'https://placehold.co/600x400/808080/FFFFFF?text=No+Image',
      content: contentText,
      category: json['category'] ?? 'Umum',
      // Gunakan field 'description' jika ada, atau potong dari 'content'
      description: json['description'] ?? (contentText.length > 100 ? '${contentText.substring(0, 100)}...' : contentText),
    );
  }
}

class HealthArticlePage extends StatefulWidget {
  final User user;
  
  const HealthArticlePage({super.key, required this.user});

  @override
  State<HealthArticlePage> createState() => _HealthArticlePageState();
}

class _HealthArticlePageState extends State<HealthArticlePage> {
  // PENTING! GANTI INI DENGAN LINK VERCEL ANDA
  final String _apiUrl = "https://artikel-api-puce.vercel.app/api/artikel"; 
  late Future<List<Article>> _articlesFuture;

  @override
  void initState() {
    super.initState();
    _articlesFuture = _fetchArticles();
  }
  
  // Fungsi untuk memanggil API Vercel Statis
  Future<List<Article>> _fetchArticles() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));

      if (response.statusCode == 200) {
        // Karena struktur JSON Anda { "status": "success", "data": [...] }
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        final List<dynamic> data = jsonResponse['data'] ?? [];

        if (data.isEmpty) {
          throw Exception('Tidak ada artikel ditemukan.');
        }
        
        // Mapping list JSON ke List<Article>
        return data.map((json) => Article.fromJson(json)).toList();
      } else {
        throw Exception('Gagal memuat data: Status Code ${response.statusCode}');
      }
    } catch (e) {
      // Jika JSON Anda berbentuk List murni [...] (tanpa wrapper "data"), coba parse langsung:
      // final List<dynamic> data = jsonDecode(response.body);
      throw Exception('Gagal terhubung ke API. Pastikan URL benar. Error: $e');
    }
  }

  // Fungsi untuk membuka link sumber artikel (opsional)
  void _openSourceLink(String url) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Membuka sumber asli: $url')),
    );
    // Jika mau implementasi sungguhan:
    // launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Artikel Kesehatan Hewan'),
      ),
      body: FutureBuilder<List<Article>>(
        future: _articlesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: kTealDark));
          }
          if (snapshot.hasError) {
            return Center(child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Gagal memuat artikel.\n${snapshot.error.toString().replaceFirst("Exception: ", "")}', 
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _articlesFuture = _fetchArticles();
                      });
                    }, 
                    child: const Text("Coba Lagi")
                  )
                ],
              ),
            ));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Tidak ada artikel ditemukan.'),
            );
          }

          final articles = snapshot.data!;
          
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: articles.length,
            itemBuilder: (context, index) {
              final article = articles[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: InkWell(
                  onTap: () => _openSourceLink(article.sourceLink),
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Gambar Artikel Full Width
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                        child: Image.network(
                          article.imageUrl,
                          width: double.infinity,
                          height: 180,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => 
                            Container(height: 180, color: Colors.grey[200], child: const Icon(Icons.broken_image, size: 50, color: Colors.grey)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Kategori (Chip Kecil)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: kOrange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                article.category.toUpperCase(),
                                style: const TextStyle(color: kOrange, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Judul
                            Text(
                              article.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: kTextDark),
                            ),
                            const SizedBox(height: 8),
                            // Deskripsi / Ringkasan (yang tadi error)
                            Text(
                              article.description, // Sekarang properti ini sudah ada!
                              style: TextStyle(color: Colors.grey[600], fontSize: 14),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 12),
                            // Link Baca Selengkapnya
                            Row(
                              children: [
                                Text('Baca Selengkapnya', style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
                                const SizedBox(width: 4),
                                Icon(Icons.arrow_forward, size: 16, color: Theme.of(context).primaryColor),
                              ],
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}