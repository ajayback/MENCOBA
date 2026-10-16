import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/services/dashboard_service.dart';

void main() {
  test('requests dashboard with GET and parses admin staff summary', () async {
    late http.BaseRequest request;
    final service = DashboardService(
      baseUrl: 'https://example.com/api',
      client: MockClient((incoming) async {
        request = incoming;
        return http.Response(
          '{"sukses":"1","is_admin":"1","total_belum":108,'
          '"summary":[{"staf":"Fierly","jumlah":14}]}',
          200,
        );
      }),
    );

    final result = await service.fetchDashboard(nama: 'Admin User');

    expect(request.method, 'GET');
    expect(request.url.queryParameters, {
      'nama': 'Admin User',
      'action': 'dashboard',
    });
    expect(result.isAdmin, isTrue);
    expect(result.totalBelum, 108);
    expect(result.summary, hasLength(1));
    expect(result.summary.single.staf, 'Fierly');
    expect(result.summary.single.jumlah, 14);
  });

  test('parses non-admin dashboard without staff summary', () async {
    final service = DashboardService(
      baseUrl: 'https://example.com/api',
      client: MockClient((_) async =>
          http.Response('{"sukses":"1","is_admin":"0","total_belum":18}', 200)),
    );

    final result = await service.fetchDashboard(nama: 'Staf User');

    expect(result.isAdmin, isFalse);
    expect(result.totalBelum, 18);
    expect(result.summary, isEmpty);
  });
}
