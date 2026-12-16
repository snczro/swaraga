import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../features/auth/data/auth_service.dart';
import '../config/api_config.dart';

class CultureService {
  /// Di-bump setiap data berubah (bookmark, progres, nama) supaya
  /// tab lain (Beranda, Belajar, Arsip, Profil) reload sendiri.
  static final ValueNotifier<int> dataVersion = ValueNotifier<int>(0);
  static void notifyChanged() => dataVersion.value++;

  /// Jadi true kalau server balas 401 (token tidak valid). Didengar MainShell.
  static final ValueNotifier<bool> sessionExpired = ValueNotifier<bool>(false);

  final AuthService _authService = AuthService();

  Future<Map<String, String>> _authHeaders() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  http.Response _check(http.Response response) {
    if (response.statusCode == 401) {
      sessionExpired.value = true;
      throw Exception('Sesi berakhir, silakan masuk lagi.');
    }
    return response;
  }

  /// Ambil data ringkasan untuk HomeScreen (provinces, dances, archives)
  Future<Map<String, dynamic>> getHomeData() async {
    final response = _check(await http.get(
      Uri.parse('${ApiConfig.baseUrl}/home'),
      headers: await _authHeaders(),
    ));

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    }
    throw Exception('Gagal memuat data beranda (${response.statusCode})');
  }

  /// Ambil daftar tarian (opsional filter level, provinceId, search)
  Future<List<Map<String, dynamic>>> getDances({
    String? level,
    int? provinceId,
    String? search,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/dances').replace(
      queryParameters: {
        if (level != null && level.isNotEmpty && level != 'Semua')
          'level': level,
        if (provinceId != null) 'province_id': provinceId.toString(),
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );

    final response = _check(await http.get(uri, headers: await _authHeaders()));

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    throw Exception('Gagal memuat daftar tarian (${response.statusCode})');
  }

  /// Ambil daftar arsip budaya (opsional filter category, provinceId, search)
  Future<List<Map<String, dynamic>>> getArchives({
    String? category,
    int? provinceId,
    String? search,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/archives').replace(
      queryParameters: {
        if (category != null && category.isNotEmpty && category != 'Semua')
          'category': category,
        if (provinceId != null) 'province_id': provinceId.toString(),
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );

    final response = _check(await http.get(uri, headers: await _authHeaders()));

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    throw Exception('Gagal memuat arsip budaya (${response.statusCode})');
  }

  /// Tandai satu step tarian selesai
  Future<Map<String, dynamic>> completeDanceStep(int stepId) async {
    final response = _check(await http.post(
      Uri.parse('${ApiConfig.baseUrl}/dances/steps/$stepId/complete'),
      headers: await _authHeaders(),
    ));

    if (response.statusCode == 200) {
      notifyChanged();
      return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    }
    throw Exception('Gagal menyimpan progres latihan');
  }

  /// Toggle simpan/hapus bookmark arsip
  Future<bool> toggleBookmark(int archiveId) async {
    final response = _check(await http.post(
      Uri.parse('${ApiConfig.baseUrl}/archives/$archiveId/bookmark'),
      headers: await _authHeaders(),
    ));

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map;
      notifyChanged();
      return body['bookmarked'] == true;
    }
    throw Exception('Gagal mengubah status simpan arsip');
  }

  /// Ambil data profil user & statistik belajar
  Future<Map<String, dynamic>> getProfile() async {
    final response = _check(await http.get(
      Uri.parse('${ApiConfig.baseUrl}/profile'),
      headers: await _authHeaders(),
    ));

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    }
    throw Exception('Gagal memuat data profil (${response.statusCode})');
  }

  /// Ambil daftar arsip yang disimpan (bookmarked) oleh user
  Future<List<Map<String, dynamic>>> getBookmarkedArchives() async {
    final response = _check(await http.get(
      Uri.parse('${ApiConfig.baseUrl}/bookmarks'),
      headers: await _authHeaders(),
    ));

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    throw Exception('Gagal memuat arsip tersimpan (${response.statusCode})');
  }

  /// Perbarui nama profil user
  Future<Map<String, dynamic>> updateProfile({required String name}) async {
    final response = _check(await http.put(
      Uri.parse('${ApiConfig.baseUrl}/profile'),
      headers: await _authHeaders(),
      body: jsonEncode({'name': name.trim()}),
    ));

    if (response.statusCode == 200) {
      notifyChanged();
      return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    }
    throw Exception('Gagal memperbarui profil (${response.statusCode})');
  }
}