class AppData {
  final int id;
  final String title;
  final String category;
  final String status;
  final String date;
  final String description;
  final int price;

  const AppData({
    required this.id,
    required this.title,
    required this.category,
    required this.status,
    required this.date,
    required this.description,
    required this.price,
  });
}

const demoData = <AppData>[
  AppData(
      id: 1,
      title: 'Laptop ASUS',
      category: 'Elektronik',
      status: 'Aktif',
      date: '12 Okt 2026',
      description: 'Laptop untuk pekerjaan administrasi dan pengolahan data.',
      price: 8500000),
  AppData(
      id: 2,
      title: 'Buku Pemrograman',
      category: 'Buku',
      status: 'Aktif',
      date: '10 Okt 2026',
      description: 'Buku referensi pemrograman dan pengembangan aplikasi.',
      price: 185000),
  AppData(
      id: 3,
      title: 'Mouse Wireless',
      category: 'Aksesori',
      status: 'Pending',
      date: '8 Okt 2026',
      description: 'Mouse nirkabel untuk kebutuhan kerja sehari-hari.',
      price: 250000),
  AppData(
      id: 4,
      title: 'Keyboard Mekanik',
      category: 'Aksesori',
      status: 'Aktif',
      date: '5 Okt 2026',
      description: 'Keyboard mekanik dengan layout ringkas.',
      price: 675000),
  AppData(
      id: 5,
      title: 'Monitor 24 inch',
      category: 'Elektronik',
      status: 'Selesai',
      date: '2 Okt 2026',
      description: 'Monitor eksternal untuk produktivitas.',
      price: 1750000),
  AppData(
      id: 6,
      title: 'Headphone',
      category: 'Aksesori',
      status: 'Pending',
      date: '28 Sep 2026',
      description: 'Headphone untuk rapat daring dan mendengarkan audio.',
      price: 420000),
];

String rupiah(int value) {
  final digits = value.toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    out.write(digits[i]);
    final remaining = digits.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) out.write('.');
  }
  return 'Rp ${out.toString()}';
}
