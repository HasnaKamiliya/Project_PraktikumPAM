import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';

class ArtikelService {
  final String baseUrl = 'https://artikel-api-puce.vercel.app/api';

  Future<List<Artikel>> fetchArtikels() async {
    final url = Uri.parse('$baseUrl/artikel');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body) as List<dynamic>;
      return jsonList.map((jsonItem) => Artikel.fromJson(jsonItem as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to load artikels: ${response.statusCode}');
    }
  }
}
