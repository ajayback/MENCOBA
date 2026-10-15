import 'package:flutter/material.dart';

import '../app_config.dart';
import '../models/app_data.dart';

class DataDetailScreen extends StatelessWidget {
  final AppData item;
  const DataDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final statusColor = item.status == 'Aktif'
        ? const Color(0xFF0C9B70)
        : item.status == 'Pending'
            ? const Color(0xFFCB8200)
            : const Color(0xFF7252D6);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Data')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 66,
                      height: 66,
                      decoration: BoxDecoration(
                          color: const Color(0xFFE4EEFF),
                          borderRadius: BorderRadius.circular(18)),
                      child: const Icon(Icons.inventory_2_outlined,
                          color: appBlue, size: 35),
                    ),
                    const SizedBox(height: 16),
                    Text(item.title,
                        style: const TextStyle(
                            fontSize: 23, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(30)),
                      child: Text(item.status,
                          style: TextStyle(
                              color: statusColor, fontWeight: FontWeight.w600)),
                    ),
                    const Divider(height: 32),
                    _detailRow(
                        Icons.category_outlined, 'Kategori', item.category),
                    _detailRow(Icons.calendar_month_outlined, 'Tanggal dibuat',
                        item.date),
                    _detailRow(Icons.description_outlined, 'Deskripsi',
                        item.description),
                    _detailRow(
                        Icons.payments_outlined, 'Harga', rupiah(item.price)),
                    const SizedBox(height: 12),
                    SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Kembali'))),
                  ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: Colors.blueGrey, size: 21),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ])),
      ]),
    );
  }
}
