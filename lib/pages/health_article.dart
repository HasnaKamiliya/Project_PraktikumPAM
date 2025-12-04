import 'package:flutter/material.dart';
import '../models/article_model.dart';
import '../helpers/artikel_service.dart';
import 'artikel_detail_screen.dart';

class ArtikelListScreen extends StatefulWidget {
  const ArtikelListScreen({super.key});

  @override
  _ArtikelListScreenState createState() => _ArtikelListScreenState();
}

class _ArtikelListScreenState extends State<ArtikelListScreen> {
  late Future<List<Artikel>> futureArtikels;
  
  List<Artikel> filteredArtikels = [];
  
  final TextEditingController _searchController = TextEditingController();

  List<Artikel> _allArtikels = [];

  @override
  void initState() {
    super.initState();
    futureArtikels = ArtikelService().fetchArtikels();
    
    _searchController.addListener(_filterArtikels);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterArtikels);
    _searchController.dispose();
    super.dispose();
  }

  void _filterArtikels() {
    final query = _searchController.text.toLowerCase();
    
    setState(() {
      if (query.isEmpty) {
        filteredArtikels = _allArtikels;
      } else {
        filteredArtikels = _allArtikels.where((artikel) {
          final titleLower = artikel.title.toLowerCase();
          final summaryLower = artikel.summary.toLowerCase();
          return titleLower.contains(query) || summaryLower.contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white, 
        title: const Text('Daftar Artikel', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Color(0xFF81D4FA),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari artikel...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          _filterArtikels();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0),
              ),
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<Artikel>>(
        future: futureArtikels,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}', textAlign: TextAlign.center));
          } 
          
          if (snapshot.hasData && _allArtikels.isEmpty) {
            _allArtikels = snapshot.data!;
            // Inisialisasi filteredArtikels HANYA jika _allArtikels belum diisi
            // Ini mencegah list ter-reset saat widget direbuild
            WidgetsBinding.instance.addPostFrameCallback((_) {
               if(mounted) {
                   setState(() {
                       filteredArtikels = _allArtikels;
                   });
               }
            });
          }
          
          if (filteredArtikels.isEmpty) {
             // Cek jika ada data sama sekali tapi hasil filter kosong
            if (_allArtikels.isNotEmpty && _searchController.text.isNotEmpty) {
                 return const Center(child: Text('Tidak ada artikel yang cocok dengan pencarian Anda.'));
            }
             // Cek jika memang tidak ada data
            if (!_searchController.text.isNotEmpty && _allArtikels.isEmpty) {
                 return const Center(child: Text('Tidak ada artikel yang tersedia.'));
            }
          }
          
          return ListView.builder(
            itemCount: filteredArtikels.length,
            itemBuilder: (context, index) {
              final artikel = filteredArtikels[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10.0),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.network(
                      artikel.image,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.article, size: 40),
                    ),
                  ),
                  title: Text(
                    artikel.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${artikel.author.isNotEmpty ? artikel.author : "Anonim"} • ${artikel.publishedAt.toLocal().toString().split(' ')[0]}',
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ArtikelDetailScreen(artikel: artikel),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}