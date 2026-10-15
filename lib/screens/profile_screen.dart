import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  final String name;
  final String jabatan;
  final String nik;
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.name,
    required this.jabatan,
    required this.nik,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 18),
        const CircleAvatar(radius: 42, child: Icon(Icons.person, size: 48)),
        const SizedBox(height: 12),
        Center(
            child: Text(name,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold))),
        Center(
            child:
                Text(jabatan, style: const TextStyle(color: Colors.blueGrey))),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Detail akun',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _profileInfoRow('NIK', nik),
                _profileInfoRow('Jabatan', jabatan),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Keluar'),
            onTap: onLogout,
          ),
        ),
      ],
    );
  }

  Widget _profileInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(label,
                style: const TextStyle(
                    color: Colors.blueGrey, fontWeight: FontWeight.w600)),
          ),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
