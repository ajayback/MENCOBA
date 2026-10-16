import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/services/pending_data_service.dart';

void main() {
  test('requests list with GET and parses data rows', () async {
    late http.BaseRequest request;
    final service = PendingDataService(
      baseUrl: 'https://example.com/api',
      client: MockClient((incoming) async {
        request = incoming;
        return http.Response(
          '{"sukses":"1","data":[{"row":4,"nama":"TINI SUPRIATIN",'
          '"center":"301 - PESANTREN 301","client_id":"AGT/212/002"}]}',
          200,
        );
      }),
    );

    final records = await service.fetchList(nama: 'Andi Ageng Jailani');

    expect(request.method, 'GET');
    expect(request.url.queryParameters, {
      'nama': 'Andi Ageng Jailani',
      'action': 'list',
    });
    expect(records, hasLength(1));
    expect(records.single.row, 4);
    expect(records.single.value('nama'), 'TINI SUPRIATIN');
  });

  test('requests detail by row with GET and parses detail fields', () async {
    late http.BaseRequest request;
    final service = PendingDataService(
      baseUrl: 'https://example.com/api',
      client: MockClient((incoming) async {
        request = incoming;
        return http.Response(
          '{"sukses":"1","row":4,"nama":"TINI SUPRIATIN",'
          '"tgl_monitoring":"","user_monitoring":""}',
          200,
        );
      }),
    );

    final record = await service.fetchDetail(row: 4);

    expect(request.method, 'GET');
    expect(request.url.queryParameters, {
      'row': '4',
      'action': 'detail',
    });
    expect(record.row, 4);
    expect(record.value('nama'), 'TINI SUPRIATIN');
    expect(record.value('tgl_monitoring'), isEmpty);
  });
}
