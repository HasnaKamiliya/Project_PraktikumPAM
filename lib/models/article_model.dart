class Article {
  final String title;
  final String imageUrl;
  final String category;
  final String sourceUrl;
  final String description; // PROPERTI BARU DITAMBAHKAN

  Article({
    required this.title, 
    required this.imageUrl, 
    required this.category,
    required this.sourceUrl,
    required this.description, // Wajib diisi
  });

  // Parsing JSON yang 'Pintar' (Bisa baca NewsAPI atau Vercel API)
  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      title: json['title'] ?? 'Info Kesehatan',
      
      // Cek field gambar: Prioritas NewsAPI ('urlToImage'), lalu Vercel ('image_url'), lalu placeholder
      imageUrl: json['urlToImage'] ?? json['image_url'] ?? 'https://placehold.co/600x400/png?text=HaloVet',
      
      // Cek field kategori (NewsAPI biasanya tidak ada kategori spesifik, jadi default 'Umum')
      category: json['category'] ?? 'Umum',
      
      // Cek field URL sumber: Prioritas NewsAPI ('url'), lalu Vercel ('source_link')
      sourceUrl: json['url'] ?? json['source_link'] ?? '',
      
      // Cek field deskripsi: Prioritas NewsAPI ('description'), lalu Vercel ('content')
      description: json['description'] ?? json['content'] ?? 'Tidak ada deskripsi tersedia.',
    );
  }
}