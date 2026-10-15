# MyApp — Flutter Starter

Starter aplikasi Flutter dengan:
- Splash screen
- Login demo
- Dashboard ringkasan
- Daftar data, pencarian, filter status
- Halaman detail data
- Navigasi bawah dan logout

## Jalankan di GitHub Codespaces

```bash
flutter pub get
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080
```

Di Codespaces, buka tab **Ports**, ubah port `8080` menjadi **Public** hanya jika diperlukan, lalu klik Open in Browser. Untuk data privat, sebaiknya gunakan akses privat.

## Catatan penting

Login pada versi ini hanya demo: username dan password apa saja yang tidak kosong akan masuk. Daftar data juga masih berupa data lokal contoh. Sebelum digunakan sungguhan, sambungkan login dan daftar data ke API milik Anda, gunakan HTTPS, validasi token di server, dan jangan menyimpan rahasia server di dalam aplikasi.
