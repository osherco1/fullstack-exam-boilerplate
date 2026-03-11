import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/player_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  ApiService._internal();

  static const String baseUrl = 'http://localhost:3000';

  /// Fetches cached players from GET /api/players.
  Future<List<Player>> fetchCachedPlayers() async {
    final list = await getList('/api/players');
    if (list == null) return [];
    return list
        .map((e) => Player.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Triggers CSV processing via GET /player. Returns the CSV body or null on failure.
  Future<String?> triggerCsvDownload() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/player'));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.body;
      }
      return null;
    } catch (_) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> get(String path) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl$path'));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<dynamic>?> getList(String path) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl$path'));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as List<dynamic>?;
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> post(String path, Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$path'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }
}
