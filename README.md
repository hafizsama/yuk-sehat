# Yuk Sehat

**Personal Health & Wellness Tracker**

Yuk Sehat merupakan aplikasi mobile berbasis Flutter yang dirancang untuk membantu pengguna
mencatat, memantau, dan mengelola informasi kesehatan pribadi serta membangun kebiasaan hidup sehat.

Aplikasi ini dikembangkan sebagai proyek akhir mata kuliah Pengembangan Aplikasi Mobile di UIN Sunan
Gunung Djati Bandung.

---

## Informasi Aplikasi

| Informasi          | Keterangan                   |
|--------------------|------------------------------|
| Nama aplikasi      | Yuk Sehat                    |
| Versi              | 1.0.0                        |
| Platform           | Android                      |
| Package name       | app.project.yuksehat         |
| Framework          | Flutter                      |
| Bahasa pemrograman | Dart                         |
| Database           | SQLite                       |
| State management   | Riverpod                     |
| Minimum Android    | Android 7.0 (API 24)         |
| Target SDK         | API 36                       |
| Status             | Dalam peninjauan Google Play |

## Latar Belakang

Kesadaran terhadap kesehatan pribadi merupakan bagian penting dalam kehidupan sehari-hari. Namun,
pencatatan informasi kesehatan sering kali dilakukan secara tidak teratur dan tersebar.

Yuk Sehat hadir sebagai solusi digital yang membantu pengguna mengelola catatan kesehatan dan
aktivitas harian dalam satu aplikasi yang mudah digunakan.

## Tujuan

- Mempermudah pencatatan kesehatan pribadi.
- Membantu memantau kebiasaan hidup sehari-hari.
- Menyediakan riwayat dan statistik kesehatan.
- Membantu pengguna mengatur jadwal pengingat obat.
- Mendukung pengelolaan privasi data pengguna.

## Fitur Utama

| Fitur               | Deskripsi                                                                                 |
|---------------------|-------------------------------------------------------------------------------------------|
| Dashboard           | Ringkasan informasi kesehatan pengguna                                                    |
| Health Record       | Pencatatan berat badan, tekanan darah, detak jantung, suhu tubuh, dan informasi kesehatan |
| BMI                 | Perhitungan indeks massa tubuh                                                            |
| Water Tracker       | Pencatatan konsumsi air harian                                                            |
| Sleep Tracker       | Pencatatan durasi dan kualitas tidur                                                      |
| Activity Tracker    | Pencatatan aktivitas fisik dan langkah kaki                                               |
| Medication Reminder | Pengelolaan jadwal dan pengingat obat                                                     |
| Mood Tracker        | Pencatatan suasana hati                                                                   |
| Symptom Tracker     | Pencatatan gejala kesehatan                                                               |
| Statistics          | Visualisasi perkembangan catatan kesehatan                                                |
| PDF Report          | Ekspor laporan kesehatan dalam format PDF                                                 |
| Data Management     | Pengelolaan data dan privasi pengguna                                                     |

## Tampilan Aplikasi

### Dashboard dan Pemantauan Kesehatan

|                               Dashboard                                |                                 Catatan Kesehatan                                  |                             Konsumsi Air                              |
|:----------------------------------------------------------------------:|:----------------------------------------------------------------------------------:|:---------------------------------------------------------------------:|
| <img src="docs/screenshots/dashboard.png" width="230" alt="Dashboard"> | <img src="docs/screenshots/health-record.png" width="230" alt="Catatan Kesehatan"> | <img src="docs/screenshots/water.png" width="230" alt="Konsumsi Air"> |

### Manajemen Kesehatan Harian

|                             Pemantauan Tidur                              |                                Pengingat Obat                                |                                Statistik Kesehatan                                |
|:-------------------------------------------------------------------------:|:----------------------------------------------------------------------------:|:---------------------------------------------------------------------------------:|
| <img src="docs/screenshots/sleep.png" width="230" alt="Pemantauan Tidur"> | <img src="docs/screenshots/medication.png" width="230" alt="Pengingat Obat"> | <img src="docs/screenshots/statistics.png" width="230" alt="Statistik Kesehatan"> |

## Teknologi

| Teknologi           | Kegunaan                               |
|---------------------|----------------------------------------|
| Flutter             | Framework pengembangan aplikasi mobile |
| Dart                | Bahasa pemrograman utama               |
| SQLite              | Penyimpanan data lokal                 |
| Riverpod            | Pengelolaan state aplikasi             |
| Material Design     | Desain antarmuka pengguna              |
| Local Notifications | Pengingat dan notifikasi lokal         |
| PDF Reporting       | Pembuatan laporan kesehatan            |
| Git dan GitHub      | Version control dan dokumentasi        |
| Google Play Console | Distribusi aplikasi Android            |

## Arsitektur Sistem

Aplikasi menggunakan pendekatan modular berdasarkan fitur, dengan pemisahan antarmuka, pengelolaan
state, logika data, dan layanan aplikasi.

```mermaid
flowchart TD
    A[Pengguna] --> B[Flutter User Interface]
    B --> C[Riverpod State Management]
    C --> D[Repository]
    D --> E[SQLite Database]
    C --> F[Application Services]
    F --> G[Local Notifications]
    F --> H[PDF Reports]
```

### Alur Sistem

1. Pengguna berinteraksi melalui antarmuka Flutter.
2. Riverpod mengelola state dan perubahan data aplikasi.
3. Repository menangani operasi penyimpanan dan pengambilan data.
4. SQLite menyimpan catatan kesehatan secara lokal.
5. Application Services mendukung notifikasi dan pembuatan laporan PDF.
6. Informasi ditampilkan kembali kepada pengguna melalui antarmuka aplikasi.

## Struktur Project

Berikut ringkasan struktur direktori aplikasi:

```text
yuk-sehat/
├── android/
├── assets/
│   ├── fonts/
│   ├── icons/
│   └── images/
├── docs/
│   └── screenshots/
│       ├── dashboard.png
│       ├── health-record.png
│       ├── water.png
│       ├── sleep.png
│       ├── medication.png
│       └── statistics.png
├── lib/
│   ├── core/
│   ├── features/
│   ├── services/
│   ├── app.dart
│   └── main.dart
├── test/
├── .gitignore
├── analysis_options.yaml
├── flutter_launcher_icons.yaml
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

### Penjelasan Direktori

- `android/`: konfigurasi platform Android.
- `assets/`: aset visual, ikon, dan font aplikasi.
- `docs/screenshots/`: dokumentasi tampilan aplikasi.
- `lib/core/`: komponen dan konfigurasi utama aplikasi.
- `lib/features/`: modul fitur kesehatan.
- `lib/services/`: layanan pendukung aplikasi.
- `test/`: pengujian aplikasi.
- `pubspec.yaml`: konfigurasi dan dependencies Flutter.

## Instalasi dan Menjalankan Project

### Prasyarat

Pastikan perangkat telah memiliki:

- Flutter SDK
- Dart SDK
- Android Studio atau Visual Studio Code
- Android SDK
- Emulator Android atau perangkat Android fisik
- Git

### 1. Clone Repository

```bash
git clone https://github.com/hafizsama/yuk-sehat.git
cd yuk-sehat
```

Jika repository bersifat private, pengguna harus memiliki izin akses.

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Periksa Environment

```bash
flutter doctor
```

### 4. Periksa Perangkat Android

```bash
flutter devices
```

### 5. Jalankan Aplikasi

Hubungkan perangkat Android atau jalankan emulator Android.

```bash
flutter run
```

### 6. Analisis Source Code

```bash
flutter analyze
```

### 7. Jalankan Pengujian

```bash
flutter test
```

## Keamanan dan Privasi

Yuk Sehat menggunakan penyimpanan lokal untuk catatan kesehatan pribadi pengguna.

Aplikasi menyediakan fitur pengelolaan data dan privasi pengguna.

File keystore, password signing, dan konfigurasi lokal yang sensitif tidak disertakan dalam
repository untuk menjaga keamanan.

Build release untuk Google Play membutuhkan konfigurasi signing yang sesuai dan tidak dibagikan
melalui repository ini.

### Kebijakan Privasi

[Kebijakan Privasi Yuk Sehat](https://sites.google.com/view/yuk-sehat-kebijakan-privasi)

## Implementasi dan Pengujian

Pengembangan aplikasi mencakup implementasi fitur, pengujian pada perangkat Android, serta pengujian
distribusi melalui jalur internal Google Play.

| Tahapan                          | Status       |
|----------------------------------|--------------|
| Implementasi fitur aplikasi      | Selesai      |
| Build Android App Bundle         | Selesai      |
| Upload Google Play Console       | Selesai      |
| Pengujian internal Google Play   | Selesai      |
| Instalasi pada perangkat Android | Berhasil     |
| Pengiriman rilis produksi        | Selesai      |
| Peninjauan Google Play           | Dalam proses |

**Perangkat pengujian:** Redmi Note 12.

## Distribusi Aplikasi

Yuk Sehat versi 1.0.0 telah diunggah ke Google Play Console dan sedang melalui proses peninjauan
untuk rilis produksi.

[Google Play Store - Yuk Sehat](https://play.google.com/store/apps/details?id=app.project.yuksehat)

Link publik aplikasi akan dapat digunakan setelah proses peninjauan dan publikasi berhasil
diselesaikan.

## Pengembangan Selanjutnya

Beberapa pengembangan yang dapat dilakukan pada versi mendatang:

- Peningkatan visualisasi statistik kesehatan.
- Pengembangan fitur pengingat yang lebih fleksibel.
- Peningkatan aksesibilitas antarmuka pengguna.
- Optimalisasi performa dan pengalaman pengguna.
- Pengembangan integrasi perangkat kesehatan yang kompatibel.

## Disclaimer

Yuk Sehat merupakan aplikasi pencatatan dan pemantauan kesehatan pribadi.

Aplikasi ini bukan alat diagnosis medis dan tidak menggantikan konsultasi maupun penanganan dari
tenaga kesehatan profesional.

## Pengembang

**Muhammad Hafiz**

UIN Sunan Gunung Djati Bandung

Proyek Akhir Mata Kuliah Pengembangan Aplikasi Mobile.

## Kesimpulan

Yuk Sehat dikembangkan sebagai solusi pencatatan kesehatan pribadi yang praktis, terstruktur, serta
mendukung pengelolaan kebiasaan hidup sehat melalui teknologi mobile.

---

**Yuk Sehat — Mulai kebiasaan sehatmu hari ini.**