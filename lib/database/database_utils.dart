import 'dart:convert';
import 'package:http/http.dart' as http;
import '../database/database_classes.dart';

class ApiService {

  static const String baseUrl = 'https://reorder-dyslexic-affix.ngrok-free.dev';

 static Future<List<Movie>> getMovies() async {

    final response = await http.get(
      Uri.parse('$baseUrl/api/movies'),
      headers: const {'ngrok-skip-browser-warning': 'true'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Movie.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load movies');
    }
  }

  static Future<List<Books>> getBooks() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/books'),
      headers: const {'ngrok-skip-browser-warning': 'true'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Books.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load books');
    }
  }

  static Future<List<TVShow>> getTVShows() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/tvshows'),
      headers: const {'ngrok-skip-browser-warning': 'true'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => TVShow.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load TV shows');
    }
  }
}