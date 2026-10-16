import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Model hasil login yang sudah dinormalisasi
class LoginResult {
  final bool success;
  final String message;
  final String nama;
  final String jabatan;
  final String isAdmin;
  final String nik;
  final Map<String, dynamic> raw;

  LoginResult({
    required this.success,
    required this.message,
    required this.nama,
    required this.jabatan,
    required this.isAdmin,
    required this.nik,
    required this.raw,
  });
}

class AuthService {
  final String baseUrl;
  final http.Client? _client;

  AuthService({required this.baseUrl, http.Client? client}) : _client = client;

  /// Login + normalisasi response dari berbagai format API.
  Future<LoginResult> login({
    required String nik,
    required String password,
  }) async {
    final url = Uri.parse(baseUrl);
    final client = _client ?? http.Client();
    late http.Response resp;

    try {
      resp = await client.post(
        url,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'nik': nik, 'password': password, 'action': 'login'},
      );

      // Google Apps Script may redirect POST responses to a temporary URL.
      // Follow that redirect as GET so the response body is available on mobile.
      final location = resp.headers['location'];
      if ((resp.statusCode == 302 || resp.statusCode == 303) &&
          location != null) {
        resp = await client.get(url.resolve(location));
      }
    } finally {
      if (_client == null) client.close();
    }

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('Server error: ${resp.statusCode}');
    }

    final decoded = utf8.decode(resp.bodyBytes);
    final Map<String, dynamic> data =
        jsonDecode(decoded) as Map<String, dynamic>;

    // ---------- Deteksi status sukses ----------
    // Format A (lama): { "pesan": 1, "nama": ..., "jabatan": ..., "nik": ... }
    // Format B (Anda): { "sukses": "1", "pesan": "sukses", "login": [ {...} ] }
    final suksesRaw = data['sukses'];
    final pesanRaw = data['pesan'];
    final isSuccess = suksesRaw?.toString() == '1' ||
        pesanRaw?.toString() == '1' ||
        pesanRaw?.toString().toLowerCase() == 'sukses' ||
        data['status']?.toString() == '1';

    // ---------- Ambil info user ----------
    // Prioritas: jika ada array "login", ambil dari elemen pertama
    Map<String, dynamic> user = {};
    final loginArr = data['login'];
    if (loginArr is List && loginArr.isNotEmpty && loginArr.first is Map) {
      user = Map<String, dynamic>.from(loginArr.first as Map);
    } else {
      // Format lama: field langsung di root
      user = data;
    }

    final nama = (user['nama'] ?? data['nama'] ?? '').toString();
    final jabatan = (user['jabatan'] ?? data['jabatan'] ?? '').toString();
    final nikFromApi = (user['nik'] ?? data['nik'] ?? nik).toString();

    final message = isSuccess
        ? (pesanRaw?.toString() ?? 'Berhasil')
        : (data['message'] ?? pesanRaw ?? 'NIK atau password salah').toString();

    return LoginResult(
      success: isSuccess,
      message: message,
      nama: nama,
      jabatan: jabatan,
      isAdmin: (user['Is_Admin'] ?? data['Is_Admin'] ?? '0').toString(),
      nik: nikFromApi,
      raw: data,
    );
  }

  static Future<void> saveUserToPrefs({
    required String nama,
    required String jabatan,
    required String isAdmin,
    required String nik,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nama', nama);
    await prefs.setString('jabatan', jabatan);
    await prefs.setString('Is_Admin', isAdmin);
    await prefs.setString('nik', nik);
  }

  static Future<Map<String, String>> readUserFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'nama': prefs.getString('nama') ?? '',
      'jabatan': prefs.getString('jabatan') ?? '',
      'Is_Admin': prefs.getString('Is_Admin') ?? '',
      'nik': prefs.getString('nik') ?? '',
    };
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('nama');
    await prefs.remove('jabatan');
    await prefs.remove('Is_Admin');
    await prefs.remove('nik');
  }
}
