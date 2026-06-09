import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class ApiService {
  static Future<String?> _getToken({bool isTeknisi = false}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(isTeknisi ? 'token_teknisi' : 'token');
  }

  static Future<Map<String, String>> _headers({
    bool withAuth = true,
    bool isTeknisi = false,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (withAuth) {
      final token = await _getToken(isTeknisi: isTeknisi);
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // GET
  static Future<Map<String, dynamic>> get(
    String endpoint, {
    bool withAuth = true,
    bool isTeknisi = false,
  }) async {
    try {
      final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
      debugPrint('GET: $url');

      final response = await http
          .get(
            url,
            headers: await _headers(withAuth: withAuth, isTeknisi: isTeknisi),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('GET Response ${response.statusCode}: ${response.body}');
      return json.decode(response.body);
    } catch (e) {
      debugPrint('GET Error $endpoint: $e');
      return {'status': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  // POST
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool withAuth = true,
    bool isTeknisi = false,
  }) async {
    try {
      final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
      debugPrint('POST: $url | Body: $body');

      final response = await http
          .post(
            url,
            headers: await _headers(withAuth: withAuth, isTeknisi: isTeknisi),
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('POST Response ${response.statusCode}: ${response.body}');
      return json.decode(response.body);
    } catch (e) {
      debugPrint('POST Error $endpoint: $e');
      return {'status': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  // PUT
  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body, {
    bool withAuth = true,
    bool isTeknisi = false,
  }) async {
    try {
      final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
      debugPrint('PUT: $url | Body: $body');

      final response = await http
          .put(
            url,
            headers: await _headers(withAuth: withAuth, isTeknisi: isTeknisi),
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('PUT Response ${response.statusCode}: ${response.body}');
      return json.decode(response.body);
    } catch (e) {
      debugPrint('PUT Error $endpoint: $e');
      return {'status': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  // DELETE
  static Future<Map<String, dynamic>> delete(
    String endpoint, {
    bool withAuth = true,
    bool isTeknisi = false,
  }) async {
    try {
      final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
      debugPrint('DELETE: $url');

      final response = await http
          .delete(
            url,
            headers: await _headers(withAuth: withAuth, isTeknisi: isTeknisi),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('DELETE Response ${response.statusCode}: ${response.body}');
      return json.decode(response.body);
    } catch (e) {
      debugPrint('DELETE Error $endpoint: $e');
      return {'status': false, 'message': 'Koneksi gagal: $e'};
    }
  }
}
