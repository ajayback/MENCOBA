import 'dart:convert';

import 'package:http/http.dart' as http;

class PendingDataRecord {
  final Map<String, dynamic> values;

  const PendingDataRecord(this.values);

  factory PendingDataRecord.fromJson(Map<String, dynamic> json) {
    final rawRow = json['row'];
    final row = rawRow is num ? rawRow.toInt() : int.tryParse('$rawRow');
    if (row == null) {
      throw const FormatException('Data tidak memiliki row yang valid.');
    }
    return PendingDataRecord(Map.unmodifiable({
      ...json,
      'row': row,
    }));
  }

  int get row => values['row'] as int;

  String value(String key) => values[key]?.toString() ?? '';
}

class PendingDataService {
  final String baseUrl;
  final http.Client? _client;

  PendingDataService({required this.baseUrl, http.Client? client})
      : _client = client;

  Future<List<PendingDataRecord>> fetchList({required String nama}) async {
    final response = await _get({
      'nama': nama,
      'action': 'list',
    });
    final decoded = _decodeObject(response);
    _ensureSuccess(decoded);

    final rawData = decoded['data'];
    if (rawData is! List) {
      throw const FormatException('Respons daftar data tidak memiliki data.');
    }

    return List.unmodifiable(rawData.map((row) {
      if (row is! Map) {
        throw const FormatException('Format item daftar data tidak valid.');
      }
      return PendingDataRecord.fromJson(Map<String, dynamic>.from(row));
    }));
  }

  Future<PendingDataRecord> fetchDetail({required int row}) async {
    final response = await _get({
      'row': '$row',
      'action': 'detail',
    });
    final decoded = _decodeObject(response);
    _ensureSuccess(decoded);
    return PendingDataRecord.fromJson(decoded);
  }

  Future<http.Response> _get(Map<String, String> parameters) async {
    final baseUri = Uri.parse(baseUrl);
    final uri = baseUri.replace(queryParameters: {
      ...baseUri.queryParameters,
      ...parameters,
    });
    final client = _client ?? http.Client();
    try {
      return await client.get(uri);
    } finally {
      if (_client == null) client.close();
    }
  }

  Map<String, dynamic> _decodeObject(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Server error: ${response.statusCode}');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Respons API bukan objek JSON.');
    }
    return decoded;
  }

  void _ensureSuccess(Map<String, dynamic> response) {
    if (response['sukses']?.toString() != '1') {
      throw const FormatException('API gagal memuat data.');
    }
  }
}
