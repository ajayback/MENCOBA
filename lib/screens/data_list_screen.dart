import 'package:flutter/material.dart';

import '../app_config.dart';
import '../services/pending_data_service.dart';
import 'data_detail_screen.dart';

class DataListScreen extends StatelessWidget {
  final String nama;
  final bool isAdmin;

  const DataListScreen({
    super.key,
    required this.nama,
    required this.isAdmin,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Data')),
      body: DataListBody(nama: nama, isAdmin: isAdmin),
    );
  }
}

class DataListBody extends StatefulWidget {
  final String nama;
  final bool isAdmin;

  const DataListBody({
    super.key,
    required this.nama,
    required this.isAdmin,
  });

  @override
  State<DataListBody> createState() => _DataListBodyState();
}

class _DataListBodyState extends State<DataListBody> {
  final _search = TextEditingController();
  String _centerFilter = 'Semua center';
  late Future<List<PendingDataRecord>> _records;

  @override
  void initState() {
    super.initState();
    _records = _fetchList();
  }

  Future<List<PendingDataRecord>> _fetchList() {
    return PendingDataService(baseUrl: apiBaseUrl).fetchList(nama: widget.nama);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<PendingDataRecord>>(
      future: _records,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Gagal memuat daftar data: ${snapshot.error}'),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _records = _fetchList()),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final allRecords = snapshot.data ?? const <PendingDataRecord>[];
        final centers = allRecords
            .map((record) => record.value('center'))
            .where((center) => center.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
        final selectedCenter =
            centers.contains(_centerFilter) || _centerFilter == 'Semua center'
                ? _centerFilter
                : 'Semua center';
        final query = _search.text.trim().toLowerCase();
        final records = allRecords.where((record) {
          final matchesSearch = [
            record.value('nama'),
            record.value('center'),
            record.value('client_id'),
          ].any((value) => value.toLowerCase().contains(query));
          final matchesCenter = selectedCenter == 'Semua center' ||
              record.value('center') == selectedCenter;
          return matchesSearch && matchesCenter;
        }).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Cari nama, center, atau client ID...',
                  prefixIcon: Icon(Icons.search),
                  suffixIcon: Icon(Icons.tune),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: DropdownButtonFormField<String>(
                initialValue: selectedCenter,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Filter per center',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                items: [
                  'Semua center',
                  ...centers,
                ]
                    .map((center) => DropdownMenuItem(
                          value: center,
                          child: Text(center, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (center) {
                  if (center != null) {
                    setState(() => _centerFilter = center);
                  }
                },
              ),
            ),
            Expanded(
              child: records.isEmpty
                  ? const Center(child: Text('Data tidak ditemukan'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: records.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final record = records[index];
                        return Card(
                          color: Colors.white,
                          child: Column(
                            children: [
                              ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: Color(0xFFE5EEFF),
                                  child: Icon(Icons.person_outline,
                                      color: appBlue),
                                ),
                                title: Text(
                                  record.value('nama').isEmpty
                                      ? 'Nama tidak tersedia'
                                      : record.value('nama'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Text(
                                    '${record.value('center')}\n${record.value('client_id')}',
                                  ),
                                ),
                                isThreeLine: true,
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => DataDetailScreen(
                                      row: record.row,
                                      isAdmin: widget.isAdmin,
                                    ),
                                  ),
                                ),
                              ),
                              ExpansionTile(
                                title: const Text('Informasi lainnya'),
                                children: [
                                  _extraRow('Row', record.value('row')),
                                  _extraRow('ID Pinjaman',
                                      record.value('id_pinjaman')),
                                  _extraRow('Group', record.value('group')),
                                  _extraRow('Produk', record.value('produk')),
                                  _extraRow('Jumlah Pinjaman',
                                      record.value('jumlah_pinjaman')),
                                  _extraRow('Staf', record.value('staf')),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _extraRow(String label, String value) {
    return ListTile(
      dense: true,
      title: Text(label, style: const TextStyle(color: Colors.blueGrey)),
      subtitle: Text(value.isEmpty ? '-' : value),
    );
  }
}
