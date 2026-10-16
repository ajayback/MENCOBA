import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/services/auth_service.dart';

void main() {
  test('follows Google Apps Script POST redirect and parses login response',
      () async {
    final requests = <http.BaseRequest>[];
    final client = MockClient((request) async {
      requests.add(request);

      if (request.url.path.endsWith('/exec')) {
        return http.Response(
          '',
          302,
          headers: {'location': 'https://script.googleusercontent.com/result'},
        );
      }

      return http.Response(
        '{"sukses":"1","pesan":"sukses","nama":"Contoh","jabatan":"Staf","nik":"123"}',
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final result = await AuthService(
      baseUrl: 'https://script.google.com/macros/s/example/exec',
      client: client,
    ).login(nik: '123', password: 'rahasia');

    expect(result.success, isTrue);
    expect(result.nama, 'Contoh');
    expect(requests, hasLength(2));
    expect(requests.first.method, 'POST');
    expect(requests.last.method, 'GET');
    expect(
      requests.last.url,
      Uri.parse('https://script.googleusercontent.com/result'),
    );
  });
}
