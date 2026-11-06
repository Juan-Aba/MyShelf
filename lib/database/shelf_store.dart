import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:http/http.dart' as http;

import '../models/shelf_item.dart';
import 'database_utils.dart';

class ShelfStore {
  static Future<List<ShelfItem>> read(User user) async {
    final response = await http.get(Uri.parse('${ApiService.baseUrl}/api/my-shelf'),
      headers: await _headers(user));
    if (response.statusCode != 200) throw Exception('Could not load your shelf.');
    return (jsonDecode(response.body) as List)
        .map((row) => ShelfItem.fromJson(row)).toList();
  }
  static Future<Map<String,String>> _headers(User user) async => {
    'Authorization': 'Bearer ${await user.getIdToken()}', 'Content-Type': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  };

  static Future<void> save(User user, ShelfItem item) async {
    if (!user.emailVerified) throw Exception('Verify your email before saving.');
    final response = await http.put(Uri.parse('${ApiService.baseUrl}/api/my-shelf'),
      headers: await _headers(user), body: jsonEncode(item.toJson()));
    if (response.statusCode != 200) throw Exception('Could not save your shelf entry.');
  }
}

