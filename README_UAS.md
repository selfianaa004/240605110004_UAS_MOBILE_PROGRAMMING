# Weather App UAS

Pengembangan dari project UTS dengan Flutter dan Open-Meteo API.

## Fitur
- Cuaca saat ini berdasarkan GPS perangkat (izin lokasi diperlukan).
- Pencarian lokasi/kota secara manual.
- Detail suhu, kelembapan, kecepatan angin, dan suhu terasa.
- Prakiraan 24 jam dan 7 hari.
- Peluang hujan serta informasi matahari terbit/terbenam.
- Refresh dan penanganan error dasar.

## Menjalankan
1. Extract folder project.
2. Buka folder `weather_app_uas_final` melalui Android Studio.
3. Pastikan Flutter SDK sudah terpasang.
4. Jalankan di terminal:
   `flutter clean`
   `flutter pub get`
   `flutter run`

Catatan:
- Saat pertama kali berjalan, izinkan akses lokasi.
- Jika izin lokasi tidak diberikan atau GPS mati, aplikasi tetap memakai koordinat awal Jakarta.
- Pencarian kota dan reverse geocoding memerlukan koneksi internet.
- Informasi hujan saat ini adalah banner di dalam aplikasi, bukan notifikasi push/background Android.


## Pembaruan desain UI
Tampilan aplikasi diperbarui menjadi modern weather dashboard dengan header gradasi biru,
kartu cuaca putih membulat, ringkasan kondisi cuaca, prakiraan per jam, dan prakiraan 7 hari.
Fitur GPS, pencarian kota, Open-Meteo API, dan halaman detail tetap dipertahankan.


## Notifikasi hujan Android
- Aplikasi meminta izin notifikasi Android 13+ saat pemeriksaan prakiraan pertama.
- Aplikasi memeriksa prakiraan 24 jam dari Open-Meteo untuk lokasi aktif.
- Jika peluang hujan tertinggi dalam 24 jam mencapai 70% atau lebih, aplikasi menampilkan notifikasi lokal "Peringatan Cuaca Hujan".
- Notifikasi diperiksa saat aplikasi dibuka dan ketika lokasi GPS/kota berubah. Ini belum merupakan pemantauan background sepanjang hari.
- Jalankan `flutter pub get` setelah membuka project agar plugin `flutter_local_notifications` terpasang.
