import 'package:flutter/material.dart';

import '../app_config.dart';
import '../services/pending_data_service.dart';

class DataDetailScreen extends StatefulWidget {
  final int row;
  final bool isAdmin;

  const DataDetailScreen({
    super.key,
    required this.row,
    required this.isAdmin,
  });

  @override
  State<DataDetailScreen> createState() => _DataDetailScreenState();
}

class _DataDetailScreenState extends State<DataDetailScreen> {
  late Future<PendingDataRecord> _detail;

  @override
  void initState() {
    super.initState();
    _detail = _fetchDetail();
  }

  Future<PendingDataRecord> _fetchDetail() {
    return PendingDataService(baseUrl: apiBaseUrl).fetchDetail(row: widget.row);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Data')),
      body: FutureBuilder<PendingDataRecord>(
        future: _detail,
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
                    Text('Gagal memuat detail data: ${snapshot.error}'),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => setState(() => _detail = _fetchDetail()),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final record = snapshot.data!;
          final fields = <(String, String)>[
            // ('Row', 'row'),
            ('Client ID', 'client_id'),
            ('ID Pinjaman', 'id_pinjaman'),
            ('Nama', 'nama'),
            ('Center', 'center'),
            ('Group', 'group'),
            ('Produk', 'produk'),
            ('Jumlah Pinjaman', 'jumlah_pinjaman'),
            ('Jangka Waktu', 'jangka_waktu'),
            ('Rate', 'rate'),
            ('Tujuan', 'tujuan'),
            ('Pinjaman Ke', 'pinjaman_ke'),
            ('Staf', 'staf'),
            ('Tanggal Pencairan', 'tanggal_pencairan'),
            if (widget.isAdmin) ...[
              ('Ceklis', 'ceklis'),
              ('Tanggal Monitoring', 'tgl_monitoring'),
              ('User Monitoring', 'user_monitoring'),
            ],
          ];

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: fields
                        .map((field) => _detailRow(
                              field.$1,
                              record.value(field.$2),
                            ))
                        .toList(),
                  ),
                ),
              ),
              if (widget.isAdmin) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('API update data monitoring belum tersedia.'),
                      ),
                    ),
                    icon: const Icon(Icons.edit_note),
                    label: const Text('Update Data Monitoring'),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Colors.blueGrey, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        const TextStyle(color: Colors.blueGrey, fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
