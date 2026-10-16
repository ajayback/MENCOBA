import 'dart:convert';

import 'package:http/http.dart' as http;

class DashboardStaffSummary {
  final String staf;
  final int jumlah;

  const DashboardStaffSummary({required this.staf, required this.jumlah});
}

class DashboardResult {
  final bool isAdmin;
  final int totalBelum;
  final List<DashboardStaffSummary> summary;

  const DashboardResult({
    required this.isAdmin,
    required this.totalBelum,
    required this.summary,
  });

  factory DashboardResult.fromJson(Map<String, dynamic> json) {
    if (json['sukses']?.toString() != '1') {
      throw const FormatException('Respons dashboard menunjukkan kegagalan.');
    }

    final total = json['total_belum'];
    if (total is! num && total is! String) {
      throw const FormatException(
          'Respons dashboard tidak memiliki total_belum.');
    }

    final rawSummary = json['summary'];
    final summary = <DashboardStaffSummary>[];
    if (rawSummary != null) {
      if (rawSummary is! List) {
        throw const FormatException('Format summary dashboard tidak valid.');
      }
      for (final row in rawSummary) {
        if (row is! Map ||
            row['staf'] == null ||
            (row['jumlah'] is! num && row['jumlah'] is! String)) {
          throw const FormatException(
              'Format data staf dashboard tidak valid.');
        }
        summary.add(DashboardStaffSummary(
          staf: row['staf'].toString(),
          jumlah: _parseInt(row['jumlah'], 'jumlah'),
        ));
      }
    }

    return DashboardResult(
      isAdmin: json['is_admin']?.toString() == '1',
      totalBelum: _parseInt(total, 'total_belum'),
      summary: List.unmodifiable(summary),
    );
  }

  static int _parseInt(Object value, String field) {
    final parsed =
        value is num ? value.toInt() : int.tryParse(value.toString());
    if (parsed == null) {
      throw FormatException('Nilai $field pada respons dashboard tidak valid.');
    }
    return parsed;
  }
}

class DashboardService {
  final String baseUrl;
  final http.Client? _client;

  DashboardService({required this.baseUrl, http.Client? client})
      : _client = client;

  Future<DashboardResult> fetchDashboard({required String nama}) async {
    final uri = Uri.parse(baseUrl).replace(queryParameters: {
      ...Uri.parse(baseUrl).queryParameters,
      'nama': nama,
      'action': 'dashboard',
    });
    final client = _client ?? http.Client();
    late http.Response response;
    try {
      response = await client.get(uri);
    } finally {
      if (_client == null) client.close();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Server error: ${response.statusCode}');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Respons dashboard bukan objek JSON.');
    }
    return DashboardResult.fromJson(decoded);
  }
}
