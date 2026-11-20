import 'dart:convert';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'database_utils.dart';
import '../models/shelf_item.dart';

String? validateUsername(String? value) =>
    RegExp(r'^[a-zA-Z0-9_]{3,20}$').hasMatch(value?.trim() ?? '')
        ? null
        : 'Use 3–20 letters, numbers, or underscores.';

class ProfileApi {
  static Future<Map<String, dynamic>> _request(String path,
      {User? user, String? username}) async {
    final uri = Uri.parse('${ApiService.baseUrl}$path');
    final headers = {
      'ngrok-skip-browser-warning': 'true',
      if (user != null) 'Authorization': 'Bearer ${await user.getIdToken()}'
    };
    final response = await (username == null
            ? http.get(uri, headers: headers)
            : http.put(uri,
                headers: {...headers, 'Content-Type': 'application/json'},
                body: jsonEncode({'username': username.trim().toLowerCase()})))
        .timeout(const Duration(seconds: 15))
        .onError<http.ClientException>((error, stack) => throw Exception(
            'Could not reach the profile server. Check your connection and make sure the updated backend is running.'))
        .onError<TimeoutException>((error, stack) => throw Exception(
            'The profile server took too long to respond. Please try again.'));
    if (response.statusCode != 200) {
      String message = 'Could not reach profiles. Please try again.';
      try {
        final data = jsonDecode(response.body);
        if (data is Map && data['error'] is String) message = data['error'];
      } catch (_) {}
      throw Exception(message);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<String?> mine(User user) async {
    final data = await _request('/api/profile', user: user);
    return data['profile']?['username'] as String?;
  }

  static Future<String> claim(User user, String username) async {
    final data = await _request('/api/profile', user: user, username: username);
    return data['profile']['username'] as String;
  }

  static Future<List<String>> search(String query) async {
    final data = await _request(
        '/api/profiles?q=${Uri.encodeQueryComponent(query.trim())}');
    return (data['profiles'] as List)
        .map((p) => p['username'] as String)
        .toList();
  }

  static Future<List<ShelfItem>> shelf(String username) async {
    final data =
        await _request('/api/profiles/${Uri.encodeComponent(username)}');
    return (data['items'] as List).map((p) => ShelfItem.fromJson(p)).toList();
  }
}
