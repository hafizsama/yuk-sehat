# Yuk Sehat

**Personal Health & Wellness Tracker**

Yuk Sehat merupakan aplikasi mobile berbasis Flutter
yang dirancang untuk membantu pengguna mencatat,
memantau, dan mengelola informasi kesehatan pribadi
serta membangun kebiasaan hidup sehat.

Aplikasi ini dikembangkan sebagai proyek akhir mata
kuliah Pengembangan Aplikasi Mobile di UIN Sunan
Gunung Djati Bandung.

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

Kesadaran terhadap kesehatan pribadi merupakan
bagian penting dalam kehidupan sehari-hari.
Namun, pencatatan informasi kesehatan sering kali
dilakukan secara tidak teratur dan tersebar.

Yuk Sehat hadir sebagai solusi digital yang membantu
pengguna mengelola catatan kesehatan dan aktivitas
harian dalam satu aplikasi yang mudah digunakan.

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

## Teknologi

- Flutter
- Dart
- SQLite
- Riverpod
- Material Design
- Local Notifications
- PDF Reporting
- Git dan GitHub
- Google Play Console

## Arsitektur Sistem

Aplikasi menggunakan pendekatan modular berdasarkan
fitur, dengan pemisahan antarmuka, pengelolaan state,
logika data, dan layanan aplikasi.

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

## Struktur Project

```text
yuk-sehat/
├── android/
├── assets/
├── lib/
│   ├── core/
│   ├── features/
│   ├── services/
│   ├── app.dart
│   └── main.dart
├── test/
├── .gitignore
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

- `core/`: komponen dan konfigurasi utama aplikasi.
- `features/`: modul fitur kesehatan.
- `services/`: layanan pendukung aplikasi.
- `assets/`: aset visual aplikasi.
- `test/`: pengujian aplikasi.

## Instalasi dan Menjalankan Project

### Prasyarat

- Flutter SDK
- Dart SDK
- Android Studio atau Visual Studio Code
- Android SDK
- Emulator Android atau perangkat Android fisik
- Git

### Clone Repository

```bash
git clone https://github.com/hafizsama/yuk-sehat.git
cd yuk-sehat
```

### Install Dependencies

```bash
flutter pub get
```

### Periksa Environment

```bash
flutter doctor
```

### Jalankan Aplikasi

Hubungkan perangkat Android atau jalankan emulator.

```bash
flutter run
```

### Pengujian

```bash
flutter analyze
flutter test
```

## Keamanan dan Privasi

Yuk Sehat menggunakan penyimpanan lokal untuk
catatan kesehatan pribadi pengguna.

Aplikasi menyediakan fitur pengelolaan data dan
privasi pengguna.

File keystore dan informasi signing release tidak
disertakan dalam repository untuk menjaga keamanan.

Build release untuk Google Play membutuhkan
konfigurasi signing yang sesuai dan tidak dibagikan
melalui repository ini.

Kebijakan privasi:

https://sites.google.com/view/yuk-sehat-kebijakan-privasi

## Implementasi dan Pengujian

Pengembangan aplikasi mencakup implementasi fitur,
pengujian pada perangkat Android, serta pengujian
distribusi melalui jalur internal Google Play.

- Implementasi fitur aplikasi: selesai.
- Build Android App Bundle: selesai.
- Pengujian internal Google Play: selesai.
- Instalasi aplikasi pada perangkat Android: berhasil.
- Rilis produksi: telah dikirim untuk ditinjau.

Perangkat pengujian: Redmi Note 12.

## Distribusi Aplikasi

Yuk Sehat versi 1.0.0 telah diunggah ke Google Play
Console dan sedang melalui proses peninjauan
untuk rilis produksi.

[Google Play Store](https://play.google.com/store/apps/details?id=app.project.yuksehat)

Link publik aplikasi akan tersedia setelah proses
peninjauan dan publikasi berhasil diselesaikan.

## Disclaimer

Yuk Sehat merupakan aplikasi pencatatan dan pemantauan
kesehatan pribadi. Aplikasi ini bukan alat diagnosis
medis dan tidak menggantikan konsultasi maupun
penanganan dari tenaga kesehatan profesional.

## Pengembang

**Muhammad Hafiz**

UIN Sunan Gunung Djati Bandung

Proyek Akhir Mata Kuliah Pengembangan Aplikasi Mobile.

## Kesimpulan

Yuk Sehat dikembangkan sebagai solusi pencatatan
kesehatan pribadi yang praktis, terstruktur, serta
mendukung pengelolaan kebiasaan hidup sehat melalui
teknologi mobile.

---

**Yuk Sehat — Mulai kebiasaan sehatmu hari ini.**