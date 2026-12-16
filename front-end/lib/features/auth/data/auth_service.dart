import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/config/api_config.dart';

class AuthService {
  static const String _tokenKey = 'swaraga_auth_token';
  static const String _userNameKey = 'swaraga_user_name';
  static const String _userEmailKey = 'swaraga_user_email';

  // Token disimpan terenkripsi; nama & email (tidak sensitif) tetap di SharedPreferences
  static const FlutterSecureStorage _secure = FlutterSecureStorage();

  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<http.Response> _post(String path, Map<String, String> data) {
    return http.post(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: _jsonHeaders,
      body: jsonEncode(data),
    );
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _post('/auth/login', {
      'email': email.trim(),
      'password': password,
    });
    final body = _decodeBody(response.body);

    if (response.statusCode == 200) {
      await _saveSession(
        token: body['token'].toString(),
        user: Map<String, dynamic>.from(body['user'] as Map),
      );
      return body;
    }
    throw Exception(_extractErrorMessage(body, 'Gagal masuk ke akun.'));
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _post('/auth/register', {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
    final body = _decodeBody(response.body);

    if (response.statusCode == 201) return body;
    throw Exception(_extractErrorMessage(body, 'Pendaftaran gagal.'));
  }

  Future<void> sendResetEmail(String email) async {
    final response = await _post('/auth/forgot-password', {'email': email.trim()});
    if (response.statusCode != 200) {
      throw Exception(_extractErrorMessage(_decodeBody(response.body), 'Gagal mengirim email.'));
    }
  }

  Future<void> logout() async {
    final token = await getToken();
    if (token != null) {
      try {
        await http.post(
          Uri.parse('${ApiConfig.baseUrl}/auth/logout'),
          headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
        );
      } catch (_) {}
    }
    await clearSession();
  }

  Future<String?> getToken() async {
    // Bersihkan token versi lama yang sempat tersimpan plaintext
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(_tokenKey)) await prefs.remove(_tokenKey);

    return _secure.read(key: _tokenKey);
  }

  /// Cek token ke server. 401 (kedaluwarsa/dicabut) => sesi dibersihkan.
  /// Jika offline/server error, sesi dianggap masih valid.
  Future<bool> validateSession() async {
    final token = await getToken();
    if (token == null || token.isEmpty) return false;

    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/profile'),
            headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 401) {
        await clearSession();
        return false;
      }
    } catch (_) {
      // offline: biarkan masuk
    }
    return true;
  }

  Future<void> clearSession() async {
    await _secure.delete(key: _tokenKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userEmailKey);
  }

  Future<void> _saveSession({
    required String token,
    required Map<String, dynamic> user,
  }) async {
    await _secure.write(key: _tokenKey, value: token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, (user['name'] ?? '').toString());
    await prefs.setString(_userEmailKey, (user['email'] ?? '').toString());
  }

  Map<String, dynamic> _decodeBody(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return <String, dynamic>{};
  }

  String _extractErrorMessage(Map<String, dynamic> body, String fallback) {
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final messages = errors[errors.keys.first];
      if (messages is List && messages.isNotEmpty) return messages.first.toString();
    }
    return (body['message'] ?? fallback).toString();
  }
}