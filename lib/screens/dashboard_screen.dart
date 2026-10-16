import 'package:flutter/material.dart';

import '../app_config.dart';
import '../models/app_data.dart';
import '../services/auth_service.dart';
import 'data_list_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String username;
  final String? nama;
  final String? jabatan;
  final String? nik;
  final String? isAdmin;

  const DashboardScreen({
    super.key,
    required this.username,
    this.nama,
    this.jabatan,
    this.nik,
    this.isAdmin,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tab = 0;

  Future<void> _logout() async {
    await AuthService.clearSession();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _openData() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const DataListScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final displayName = (widget.nama != null && widget.nama!.trim().isNotEmpty)
        ? widget.nama!
        : widget.username.contains('@')
            ? widget.username.split('@').first
            : widget.username;

    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0
            ? 'Dashboard'
            : _tab == 1
                ? 'Daftar Data'
                : 'Profil'),
        leading: const Padding(
            padding: EdgeInsets.all(14), child: Icon(Icons.fort_sharp)),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _tab == 0
          ? _dashboardBody(displayName)
          : _tab == 1
              ? const DataListBody()
              : ProfileScreen(
                  name: displayName,
                  jabatan: widget.jabatan ?? 'Pengguna aplikasi',
                  nik: widget.nik ?? widget.username,
                  onLogout: _logout,
                ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.list_alt_outlined),
              selectedIcon: Icon(Icons.list_alt),
              label: 'Data'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil'),
        ],
      ),
      floatingActionButton: _tab == 1
          ? FloatingActionButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content:
                        Text('Fitur tambah data bisa dihubungkan ke API.')),
              ),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _dashboardBody(String name) {
    final active = demoData.where((e) => e.status == 'Aktif').length;
    final pending = demoData.where((e) => e.status == 'Pending').length;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF287BFF), Color(0xFF0754CF)]),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Halo, $name',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Selamat datang kembali!',
                        style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person, color: Colors.white, size: 34)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text('Ringkasan Data',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: [
            _statCard('Total Data', '${demoData.length}', Icons.list_alt,
                const Color(0xFF2675F5)),
            _statCard('Aktif', '$active', Icons.check_circle_outline,
                const Color(0xFF0CB88A)),
            _statCard(
                'Pending', '$pending', Icons.schedule, const Color(0xFFFFA31A)),
            _statCard(
                'Selesai',
                '${demoData.where((e) => e.status == 'Selesai').length}',
                Icons.task_alt,
                const Color(0xFF8A5CF6)),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Menu Cepat',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const CircleAvatar(
                backgroundColor: Color(0xFFE4EEFF),
                child: Icon(Icons.list_alt, color: appBlue)),
            title: const Text('Daftar Data',
                style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Lihat dan cari semua data'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _openData,
          ),
        ),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE6ECF6))),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 25),
            Text(value,
                style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF172A4D))),
            Text(title,
                style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
          ]),
    );
  }
}
