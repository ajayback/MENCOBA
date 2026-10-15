import 'package:flutter/material.dart';

import '../app_config.dart';
import '../models/app_data.dart';
import 'data_detail_screen.dart';

class DataListScreen extends StatelessWidget {
  const DataListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Data')),
      body: const DataListBody(),
    );
  }
}

class DataListBody extends StatefulWidget {
  const DataListBody({super.key});

  @override
  State<DataListBody> createState() => _DataListBodyState();
}

class _DataListBodyState extends State<DataListBody> {
  final _search = TextEditingController();
  String _filter = 'Semua';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.toLowerCase();
    final rows = demoData.where((item) {
      final matchesQuery = item.title.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
      final matchesStatus = _filter == 'Semua' || item.status == _filter;
      return matchesQuery && matchesStatus;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
                hintText: 'Cari data...',
                prefixIcon: Icon(Icons.search),
                suffixIcon: Icon(Icons.tune)),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            children: ['Semua', 'Aktif', 'Pending', 'Selesai']
                .map((status) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                          label: Text(status),
                          selected: _filter == status,
                          onSelected: (_) => setState(() => _filter = status)),
                    ))
                .toList(),
          ),
        ),
        Expanded(
          child: rows.isEmpty
              ? const Center(child: Text('Data tidak ditemukan'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: rows.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = rows[index];
                    return Card(
                      color: Colors.white,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFE5EEFF),
                          child: Icon(
                              item.category == 'Elektronik'
                                  ? Icons.devices
                                  : item.category == 'Buku'
                                      ? Icons.menu_book
                                      : Icons.inventory_2,
                              color: appBlue),
                        ),
                        title: Text(item.title,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                              '${item.category} • ${item.date}\n${rupiah(item.price)}'),
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => DataDetailScreen(item: item))),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
