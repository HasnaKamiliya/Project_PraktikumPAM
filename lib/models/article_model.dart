class Artikel {
  final int id;
  final String title;
  final String url;
  final String author;
  final String category;
  final String summary;
  final String image;
  final DateTime publishedAt;

  Artikel({
    required this.id,
    required this.title,
    required this.url,
    required this.author,
    required this.category,
    required this.summary,
    required this.image,
    required this.publishedAt,
  });

  factory Artikel.fromJson(Map<String, dynamic> json) {
    return Artikel(
      id: json['id'] as int,
      title: json['title'] as String,
      url: json['url'] as String,
      author: json['author'] as String,
      category: json['category'] as String,
      summary: json['summary'] as String,
      image: json['image'] as String,
      publishedAt: DateTime.parse(json['published_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'url': url,
      'author': author,
      'category': category,
      'summary': summary,
      'image': image,
      'published_at': publishedAt.toIso8601String(),
    };
  }
}
