import 'package:flutter/material.dart';

import '../app_config.dart';
import '../services/auth_service.dart';
import '../services/dashboard_service.dart';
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
  late Future<DashboardResult> _dashboard;
  late bool _isAdmin;

  @override
  void initState() {
    super.initState();
    _isAdmin = widget.isAdmin == '1';
    _dashboard = _fetchDashboard();
  }

  Future<DashboardResult> _fetchDashboard() async {
    final name = (widget.nama != null && widget.nama!.trim().isNotEmpty)
        ? widget.nama!.trim()
        : widget.username;
    final result =
        await DashboardService(baseUrl: apiBaseUrl).fetchDashboard(nama: name);
    if (mounted) setState(() => _isAdmin = result.isAdmin);
    return result;
  }

  Future<void> _logout() async {
    await AuthService.clearSession();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _openData(String nama) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => DataListScreen(nama: nama, isAdmin: _isAdmin),
    ));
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
              ? DataListBody(nama: displayName, isAdmin: _isAdmin)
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
        FutureBuilder<DashboardResult>(
          future: _dashboard,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('Gagal memuat dashboard: ${snapshot.error}'),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () =>
                            setState(() => _dashboard = _fetchDashboard()),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final result = snapshot.data!;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _statCard(
                  'Total Belum',
                  '${result.totalBelum}',
                  Icons.schedule,
                  const Color(0xFFFFA31A),
                ),
                if (result.isAdmin) ...[
                  const SizedBox(height: 22),
                  const Text('Ringkasan per Staf',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (result.summary.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Belum ada ringkasan staf.'),
                      ),
                    )
                  else
                    ...result.summary.map(
                      (staff) => Card(
                        color: Colors.white,
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFE4EEFF),
                            child: Icon(Icons.person_outline, color: appBlue),
                          ),
                          title: Text(staff.staf,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('${staff.jumlah} data belum'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DataListScreen(
                                nama: staff.staf,
                                isAdmin: result.isAdmin,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            );
          },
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
            onTap: () => _openData(name),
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
