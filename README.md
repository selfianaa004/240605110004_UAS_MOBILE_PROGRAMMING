# 🌤️ Weather App – Mobile Programming UAS

\<p align="center">   \<b>Aplikasi Informasi Cuaca Berbasis Mobile\</b>\<br>   Developed with Flutter & Dart \</p>

## 📖 Tentang Project

Weather App merupakan aplikasi informasi cuaca berbasis Android yang dikembangkan menggunakan Flutter dan bahasa pemrograman Dart.

Aplikasi ini merupakan pengembangan dari project Ujian Tengah Semester (UTS) dengan penambahan fitur lokasi GPS, pencarian kota, prakiraan cuaca, dan notifikasi peringatan hujan.

Aplikasi menggunakan **Open-Meteo API** untuk memperoleh informasi cuaca secara online berdasarkan koordinat lokasi pengguna.

## ✨ Fitur Aplikasi

- 📍 **GPS Location** – Menampilkan cuaca berdasarkan lokasi pengguna.
- 🔍 **Search City** – Mencari informasi cuaca berdasarkan kota atau negara.
- 🌡️ **Current Weather** – Menampilkan suhu dan kondisi cuaca saat ini.
- 💧 **Weather Details** – Informasi kelembapan, kecepatan angin, dan suhu terasa.
- 🕒 **Hourly Forecast** – Prakiraan cuaca per jam selama 24 jam.
- 📅 **7 Days Forecast** – Prakiraan cuaca selama tujuh hari.
- 🌧️ **Rain Notification** – Notifikasi lokal ketika peluang hujan mencapai 70% atau lebih.
- 🌅 **Sunrise & Sunset** – Informasi waktu matahari terbit dan terbenam.
- 🔄 **Refresh Weather** – Memperbarui informasi cuaca.
- 🎨 **Modern UI** – Tampilan modern dengan desain dashboard cuaca.

## 🛠️ Teknologi

| Teknologi                   | Keterangan           |
| --------------------------- | -------------------- |
| Flutter                     | Framework aplikasi   |
| Dart                        | Bahasa pemrograman   |
| Open-Meteo API              | Data informasi cuaca |
| Geolocator                  | Mengakses GPS        |
| Geocoding                   | Pengelolaan lokasi   |
| HTTP                        | Komunikasi API       |
| Flutter Local Notifications | Notifikasi lokal     |
| Android Studio              | Development tools    |

## 📱 Tampilan Aplikasi

Tambahkan screenshot aplikasi pada folder `screenshots`.

Contoh:

```markdown
![Weather App](screenshots/home.png)
```

## 🚀 Instalasi dan Menjalankan Project

Clone repository:

```bash
git clone https://github.com/selfianaa004/240605110004_UAS_MOBILE_PROGRAMMING.git
```

Masuk ke folder project:

```bash
cd 240605110004_UAS_MOBILE_PROGRAMMING
```

Install dependencies:

```bash
flutter pub get
```

Jalankan aplikasi:

```bash
flutter run
```

## 🔔 Sistem Notifikasi Hujan

Aplikasi menggunakan package `flutter_local_notifications` untuk menampilkan notifikasi peringatan hujan pada perangkat Android.

Notifikasi akan muncul apabila peluang hujan tertinggi dalam prakiraan 24 jam mencapai 70% atau lebih.

Pemeriksaan dilakukan ketika aplikasi dibuka dan ketika lokasi diperbarui. Fitur ini belum melakukan pemantauan otomatis sepanjang hari di background.

## 🌐 Sumber API

Open-Meteo Weather Forecast API:

[https://open-meteo.com/en/docs](https://open-meteo.com/en/docs)

## 👩‍💻 Developer

**Selfiana**

- NIM: 240605110004
- Program Studi: Teknik Informatika
- Fakultas Sains dan Teknologi
- Universitas Islam Negeri Maulana Malik Ibrahim Malang

**Mata Kuliah:** Mobile Programming
**Project:** Ujian Akhir Semester (UAS)
**Kelas:** Mobile Programming C

---

\<p align="center">
&#x20; 🌤️ \<b>Weather App\</b>\<br>
&#x20; Get Weather Information Easily!
\</p>
