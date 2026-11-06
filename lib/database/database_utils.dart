import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import '../database/database_classes.dart';
import '../models/shelf_item.dart';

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

  static Future<List<ShelfItem>> getUserShelf({
    required String userName,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/userHasReviewed').replace(
        queryParameters: {'Uname': userName},
      ),
      headers: const {'ngrok-skip-browser-warning': 'true'},
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      final message = body is Map<String, dynamic> && body['error'] is String
          ? body['error'] as String
          : 'Failed to load your shelf.';
      throw Exception(message);
    }

    final List<dynamic> data = jsonDecode(response.body);
    return data.map((item) {
      final media = Map<String, dynamic>.from(item as Map);
      return ShelfItem(
        title: media['Mname'] as String,
        creator: media['company'] as String,
        type: ShelfMediaType.movie,
        color: const Color(0xFF5C4230),
        coverUrl: media['picture'] as String?,
        rating: (media['rating'] as num?)?.toInt(),
        status: media['status'] as String?,
        review: media['review'] as String?,
        liked: switch (media['liked']) { true || 1 => true, false || 0 => false, _ => null },
      );
    }).toList();
  }

  static Future<void> addMovieToShelf({
    required String name,
    required String company,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('Sign in to add a movie to your shelf.');
    }

    final userName = user.displayName?.trim();
    if (userName == null || userName.isEmpty) {
      throw Exception('Your account does not have a name set.');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/api/userHasReviewed'),
      headers: {
        'Content-Type': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      },
      body: jsonEncode({
        'Uname': userName,
        'Mname': name,
        'company': company,
      }),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      final message = body is Map<String, dynamic> && body['error'] is String
          ? body['error'] as String
          : 'Failed to add movie to shelf.';
      throw Exception(message);
    }
  }
}
